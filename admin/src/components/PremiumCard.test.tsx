import { screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, expect, it, vi } from 'vitest';
import { json, renderWithProviders } from '../test/render';
import { PremiumCard } from './PremiumCard';

const free = { premium: false, state: 'none', 'auto-renewing': false, 'lists-used': 3, 'lists-limit': 5 };
const granted = {
  premium: true,
  state: 'active',
  provider: 'manual',
  'auto-renewing': false,
  'expires-at': '2027-01-02T10:00:00Z',
  'lists-used': 3,
  'lists-limit': null,
};

function stub(status: object) {
  const fetchMock = vi.fn(async (_input: RequestInfo | URL, init?: RequestInit) => {
    if (init?.method === 'POST') return json(200, granted);
    if (init?.method === 'DELETE') return json(200, free);
    return json(200, status);
  });
  vi.stubGlobal('fetch', fetchMock);
  return fetchMock;
}

describe('PremiumCard', () => {
  it('grants and revokes Premium', async () => {
    const fetchMock = stub(free);
    renderWithProviders(<PremiumCard userId="u1" />);

    expect(await screen.findByText('Создано списков: 3 из 5')).toBeInTheDocument();
    await userEvent.click(screen.getByRole('button', { name: /Выдать Premium/ }));

    const revoke = await screen.findByRole('button', { name: 'Отозвать Premium' });
    const [url, init] = fetchMock.mock.calls[1];
    expect(String(url)).toContain('/api/admin/users/u1/subscription');
    expect(init?.body).toBe('{"days":30}');

    await userEvent.click(revoke);
    expect(await screen.findByRole('button', { name: /Выдать Premium/ })).toBeInTheDocument();
  });

  it('does not offer to revoke a purchased subscription', async () => {
    stub({ ...granted, provider: 'google_play' });
    renderWithProviders(<PremiumCard userId="u1" />);

    expect(await screen.findByText(/действует, до/)).toBeInTheDocument();
    expect(screen.queryByRole('button')).not.toBeInTheDocument();
  });
});
