import {existsSync, readdirSync, readFileSync} from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const testDirectory = path.dirname(fileURLToPath(import.meta.url));
const repositoryRoot = path.dirname(testDirectory);
const markdownFiles = [];

function collectMarkdownFiles(directory) {
    for (const entry of readdirSync(directory, {withFileTypes: true})) {
        if (entry.name === '.git' || entry.name === 'build' ||
            entry.name === 'dist')
            continue;

        const target = path.join(directory, entry.name);
        if (entry.isDirectory()) {
            collectMarkdownFiles(target);
        } else if (entry.isFile() && entry.name.endsWith('.md')) {
            markdownFiles.push(target);
        }
    }
}

function normalizeTarget(rawTarget) {
    const withoutTitle = rawTarget.trim().replace(
        /^<([^>]+)>$/, '$1').split(/[ \t]+["']/u, 1)[0];
    const withoutFragment = withoutTitle.split('#', 1)[0].split('?', 1)[0];
    return decodeURIComponent(withoutFragment);
}

function isExternal(target) {
    return /^(?:https?:|mailto:|data:|#)/u.test(target);
}

collectMarkdownFiles(repositoryRoot);

const failures = [];
const markdownLink = /!?\[[^\]]*\]\(([^)]+)\)/gu;
const htmlLink = /\b(?:href|src)="([^"]+)"/gu;

for (const file of markdownFiles) {
    const content = readFileSync(file, 'utf8');
    const candidates = [
        ...content.matchAll(markdownLink),
        ...content.matchAll(htmlLink),
    ];

    for (const match of candidates) {
        const rawTarget = match[1];
        if (isExternal(rawTarget))
            continue;

        const target = normalizeTarget(rawTarget);
        if (!target)
            continue;

        const absoluteTarget = path.resolve(path.dirname(file), target);
        if (!existsSync(absoluteTarget)) {
            failures.push(
                `${path.relative(repositoryRoot, file)} -> ${rawTarget}`);
        }
    }
}

if (failures.length > 0) {
    console.error('Broken local Markdown links:');
    for (const failure of failures)
        console.error(`- ${failure}`);
    process.exitCode = 1;
} else {
    console.log(
        `Checked local links in ${markdownFiles.length} Markdown files.`);
}
