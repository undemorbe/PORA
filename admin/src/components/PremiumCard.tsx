import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { adminApi } from '../api/endpoints';
import { formatDateTime } from '../lib/format';
import { SUBSCRIPTION_LABELS } from '../lib/labels';
import { ChartCard } from './ChartCard';

const TZ = Intl.DateTimeFormat().resolvedOptions().timeZone || 'UTC';
const GRANT_DAYS = 30;

/** Подписка пользователя; выданный вручную Premium можно отозвать, купленный — нет. */
export function PremiumCard({ userId }: { userId: string }) {
  const client = useQueryClient();
  const queryKey = ['subscription', userId];
  const query = useQuery({ queryKey, queryFn: () => adminApi.subscription(userId) });
  const change = useMutation({
    mutationFn: (days: number) =>
      days > 0 ? adminApi.grantPremium(userId, days) : adminApi.revokePremium(userId),
    onSuccess: (data) => client.setQueryData(queryKey, data),
  });

  return (
    <ChartCard title="Premium" query={query} retryLabel="Повторить загрузку подписки">
      {(sub) => (
        <>
          <p>
            Подписка: {SUBSCRIPTION_LABELS[sub.state] ?? sub.state}
            {sub.premium && sub['expires-at'] && `, до ${formatDateTime(sub['expires-at'], TZ)}`}
          </p>
          <p className="muted">
            Создано списков: {sub['lists-used']}
            {sub['lists-limit'] !== null && ` из ${sub['lists-limit']}`}
          </p>
          {!sub.premium && (
            <button type="button" className="btn" disabled={change.isPending} onClick={() => change.mutate(GRANT_DAYS)}>
              Выдать Premium на {GRANT_DAYS} дней
            </button>
          )}
          {sub.premium && sub.provider === 'manual' && (
            <button
              type="button"
              className="btn btn-danger"
              disabled={change.isPending}
              onClick={() => change.mutate(0)}
            >
              Отозвать Premium
            </button>
          )}
          {change.isError && (
            <p className="state-error" role="alert">
              Не удалось изменить подписку
            </p>
          )}
        </>
      )}
    </ChartCard>
  );
}
