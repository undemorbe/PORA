import { describe, expect, it } from 'vitest';
import { isSafeSocialUrl } from './domain/socialAuth';
import { safeInternalPath } from './router';

describe('safeInternalPath', () => {
  it('accepts normal internal paths with query and hash', () => {
    expect(safeInternalPath('/lists/123?tab=shop#top')).toBe('/lists/123?tab=shop#top');
    expect(safeInternalPath('/')).toBe('/');
  });

  it('blocks open redirect bypasses with control chars, slashes, or schemes', () => {
    expect(safeInternalPath('/\t/example.com')).toBe('/');
    expect(safeInternalPath('/\n/example.com')).toBe('/');
    expect(safeInternalPath('//example.com')).toBe('/');
    expect(safeInternalPath('/\\example.com')).toBe('/');
    expect(safeInternalPath('https://example.com')).toBe('/');
    expect(safeInternalPath('javascript:alert(1)')).toBe('/');
  });
});

describe('isSafeSocialUrl', () => {
  it('allows https URLs and rejects javascript/http/control chars', () => {
    expect(isSafeSocialUrl('https://accounts.google.com/o/oauth2/v2/auth')).toBe(true);
    expect(isSafeSocialUrl('https://t.me/porabot?start=abc')).toBe(true);
    expect(isSafeSocialUrl('javascript:alert(1)')).toBe(false);
    expect(isSafeSocialUrl('http://example.com')).toBe(false);
    expect(isSafeSocialUrl('https://example.com/\nfoo')).toBe(false);
  });
});
