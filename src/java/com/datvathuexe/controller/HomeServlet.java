package com.datvathuexe.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        List provinces = new ArrayList();
        String[] names = {"TP. Hồ Chí Minh", "Hà Nội", "Đà Nẵng", "Cần Thơ"};
        for (int i = 0; i < names.length; i++) {
            Map<String, Object> p = new HashMap<>();
            p.put("id", i + 1);
            p.put("name", names[i]);
            provinces.add(p);
        }

        List featuredCars = new ArrayList();

        Map<String, Object> car1 = new HashMap<>();
        car1.put("id", 1);
        car1.put("name", "VinFast VF 8 Plus 2024");
        car1.put("provinceName", "TP. Hồ Chí Minh");
        car1.put("avgRating", 4.9);
        car1.put("seats", 5);
        car1.put("transmission", "Số tự động");
        car1.put("fuelType", "ELECTRIC");
        car1.put("pricePerDay", 1200000);
        car1.put("thumbnail", "vf8.jpg");
        featuredCars.add(car1);

        Map<String, Object> car2 = new HashMap<>();
        car2.put("id", 2);
        car2.put("name", "VinFast VF 5 Plus");
        car2.put("provinceName", "Hà Nội");
        car2.put("avgRating", 4.8);
        car2.put("seats", 5);
        car2.put("transmission", "Số tự động");
        car2.put("fuelType", "ELECTRIC");
        car2.put("pricePerDay", 650000);
        car2.put("thumbnail", "vf5.jpg");
        featuredCars.add(car2);

        request.setAttribute("provinces", provinces);
        request.setAttribute("featuredCars", featuredCars);

        request.getRequestDispatcher("/WEB-INF/views/public/home.jsp").forward(request, response);
    }
}