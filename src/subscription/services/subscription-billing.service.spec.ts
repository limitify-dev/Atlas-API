import { SubscriptionBillingService } from './subscription-billing.service';

const day = (offset: number) => new Date(Date.now() + offset * 86_400_000);

function setup(stored: { status: string; periodEnd: Date }) {
  const prisma = {
    tenant: {
      findUnique: jest.fn().mockResolvedValue({
        id: 't1',
        subscriptionStatus: stored.status,
        currentPeriodStart: day(-90),
        currentPeriodEnd: stored.periodEnd,
        gracePeriodDays: 0,
        suspendedManually: false,
      }),
      update: jest.fn(),
    },
    studioSubscription: { updateMany: jest.fn() },
    subscriptionAuditLog: { create: jest.fn() },
  };
  return { prisma, service: new SubscriptionBillingService(prisma as never) };
}

describe('SubscriptionBillingService renewals', () => {
  it('saves the new period end when the stored status does not change', async () => {
    // Stored as ACTIVE although the period has already ended.
    const { prisma, service } = setup({ status: 'ACTIVE', periodEnd: day(-60) });
    const periodEnd = day(90).toISOString();

    await service.extendSubscription('t1', { periodEnd });

    expect(prisma.tenant.update).toHaveBeenCalledWith({
      where: { id: 't1' },
      data: expect.objectContaining({ currentPeriodEnd: new Date(periodEnd) }),
    });
  });

  it('does not write when there is nothing to change', async () => {
    const { prisma, service } = setup({ status: 'ACTIVE', periodEnd: day(90) });

    await service.recalculateStatus('t1');

    expect(prisma.tenant.update).not.toHaveBeenCalled();
  });
});
