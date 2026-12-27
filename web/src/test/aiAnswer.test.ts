import { describe, expect, it } from 'vitest';
import { cleanAnswer } from '../domain/aiAnswer';

describe('cleanAnswer', () => {
  it.each([
    [' Совет дня \n', 'Совет дня'],
    ['Thinking about dinner? Try soup.', 'Thinking about dinner? Try soup.'],
    ['<think>\nhm\n</think>\n\nСовет', 'Совет'],
    ['Thinking Process:\n1. Hm\n</think>\nСовет', 'Совет'],
    ['<think>\nUser wants', ''],
    ['Thinking Process:\n1.\nAnalyze the Request:', ''],
    ['**Thinking Process:**\n\n1. Analyze', ''],
    ["Here's a thinking process that leads to the answer:\n1. Analyze", ''],
  ])('%j → %j', (content, expected) => {
    expect(cleanAnswer(content)).toBe(expected);
  });
});
