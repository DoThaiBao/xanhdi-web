package com.datvathuexe.model;

public class Car {
    private int id;
    private int ownerId;
    private String ownerName;
    private String ownerPhone;
    private String name;
    private String licensePlate;
    private int provinceId;
    private String provinceName;
    private String districtName;
    private int seats;
    private String transmission; // Số tự động, Số sàn
    private String fuelType;     // ELECTRIC, GASOLINE
    private long pricePerDay;
    private double avgRating;
    private int tripCount;
    private String thumbnail;
    private String imageUrl;
    private String description;
    private int batteryOrFuelPercent;
    private String status = "AVAILABLE"; // AVAILABLE, UNAVAILABLE, MAINTENANCE
    private int active = 1;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }

    public String getOwnerPhone() { return ownerPhone; }
    public void setOwnerPhone(String ownerPhone) { this.ownerPhone = ownerPhone; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public int getProvinceId() { return provinceId; }
    public void setProvinceId(int provinceId) { this.provinceId = provinceId; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public String getDistrictName() { return districtName; }
    public void setDistrictName(String districtName) { this.districtName = districtName; }

    public int getSeats() { return seats; }
    public void setSeats(int seats) { this.seats = seats; }

    public String getTransmission() { return transmission; }
    public void setTransmission(String transmission) { this.transmission = transmission; }

    public String getFuelType() { return fuelType; }
    public void setFuelType(String fuelType) { this.fuelType = fuelType; }

    public long getPricePerDay() { return pricePerDay; }
    public void setPricePerDay(long pricePerDay) { this.pricePerDay = pricePerDay; }

    public double getAvgRating() { return avgRating; }
    public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

    public int getTripCount() { return tripCount; }
    public void setTripCount(int tripCount) { this.tripCount = tripCount; }

    public String getThumbnail() {
        if (thumbnail != null && !thumbnail.trim().isEmpty()) {
            return thumbnail.trim();
        }
        return imageUrl != null ? imageUrl.trim() : "";
    }

    public void setThumbnail(String thumbnail) {
        this.thumbnail = thumbnail;
        if ((this.imageUrl == null || this.imageUrl.isEmpty()) && thumbnail != null) {
            this.imageUrl = thumbnail;
        }
    }

    public String getImageUrl() {
        if (imageUrl != null && !imageUrl.trim().isEmpty()) {
            return imageUrl.trim();
        }
        return thumbnail != null ? thumbnail.trim() : "";
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
        if ((this.thumbnail == null || this.thumbnail.isEmpty()) && imageUrl != null) {
            this.thumbnail = imageUrl;
        }
    }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getBatteryOrFuelPercent() { return batteryOrFuelPercent; }
    public void setBatteryOrFuelPercent(int batteryOrFuelPercent) { this.batteryOrFuelPercent = batteryOrFuelPercent; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getActive() { return active; }
    public void setActive(int active) { this.active = active; }
}
