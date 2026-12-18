    package com.datvathuexe.controller;

    import com.datvathuexe.model.Car;
    import com.datvathuexe.util.CarStore;
    import jakarta.servlet.ServletException;
    import jakarta.servlet.annotation.WebServlet;
    import jakarta.servlet.http.HttpServlet;
    import jakarta.servlet.http.HttpServletRequest;
    import jakarta.servlet.http.HttpServletResponse;
    import java.io.IOException;
    import java.util.ArrayList;
    import java.util.Comparator;
    import java.util.HashMap;
    import java.util.List;
    import java.util.Map;

    @WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
    public class HomeServlet extends HttpServlet {

        @Override
        protected void doGet(HttpServletRequest request, HttpServletResponse response)
                throws ServletException, IOException {

            request.setCharacterEncoding("UTF-8");
            response.setContentType("text/html;charset=UTF-8");


            List<Map<String, Object>> provinces = new ArrayList<>();
            Map<Integer, String> provinceMap = CarStore.getProvinces();
            if (provinceMap != null) {
                for (Map.Entry<Integer, String> entry : provinceMap.entrySet()) {
                    Map<String, Object> p = new HashMap<>();
                    p.put("id", entry.getKey());
                    p.put("name", entry.getValue());
                    provinces.add(p);
                }
            }

            if (provinces.isEmpty()) {
                String[] fallbackNames = {"TP. Huế", "TP. Hồ Chí Minh", "Hà Nội", "Đà Nẵng", "Cần Thơ"};
                for (int i = 0; i < fallbackNames.length; i++) {
                    Map<String, Object> p = new HashMap<>();
                    p.put("id", i + 1);
                    p.put("name", fallbackNames[i]);
                    provinces.add(p);
                }
            }

            List<Car> availableCars = new ArrayList<>(CarStore.getAllCars());
            availableCars.sort(
        Comparator.comparingDouble(Car::getAvgRating).reversed()
                .thenComparingInt(Car::getTripCount).reversed()
                .thenComparingInt(Car::getId).reversed()
);


            List<Map<String, Object>> featuredCars = new ArrayList<>();
            int limit = Math.min(6, availableCars.size());
            for (int i = 0; i < limit; i++) {
                Car c = availableCars.get(i);
                Map<String, Object> item = new HashMap<>();
                item.put("id", c.getId());
                item.put("name", c.getName());
                item.put("provinceName", c.getProvinceName());
                item.put("avgRating", c.getAvgRating());
                item.put("seats", c.getSeats());
                item.put("transmission", c.getTransmission());
                item.put("fuelType", c.getFuelType());
                item.put("pricePerDay", c.getPricePerDay());
                String thumb = (c.getThumbnail() != null && !c.getThumbnail().trim().isEmpty())
                        ? c.getThumbnail()
                        : c.getImageUrl();
                item.put("thumbnail", thumb);
                item.put("imageUrl", c.getImageUrl());
                featuredCars.add(item);
            }

            request.setAttribute("provinces", provinces);
            request.setAttribute("featuredCars", featuredCars);

            request.getRequestDispatcher("/WEB-INF/views/public/home.jsp").forward(request, response);
        }
    }