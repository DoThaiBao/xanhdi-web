package com.datvathuexe.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

@WebListener
public class EscrowSettlementScheduler implements ServletContextListener {

    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        scheduler = Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "XanhDi-Escrow-24h-Scheduler");
            t.setDaemon(true);
            return t;
        });

        // Quét giải ngân tự động sau 15 giây khi khởi động, lặp lại mỗi 60 giây
        scheduler.scheduleWithFixedDelay(() -> {
            try {
                int settled = WalletStore.processAllMaturedHolds();
                if (settled > 0) {
                    System.out.println("[EscrowScheduler] Đã tự động giải ngân 24h & cộng phí sàn cho " + settled + " đơn.");
                }
            } catch (Exception e) {
                System.err.println("[EscrowScheduler] Lỗi quét giải ngân 24h: " + e.getMessage());
            }
        }, 15, 60, TimeUnit.SECONDS);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (scheduler != null) {
            scheduler.shutdownNow();
        }
    }
}