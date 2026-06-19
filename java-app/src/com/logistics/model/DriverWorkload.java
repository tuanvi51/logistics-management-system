package com.logistics.model;

public class DriverWorkload {
    private String driverName;
    private String licenseNo;
    private String assignedVehicle;
    private int completedLegs;
    private int inTransitLegs;
    private double totalDrivingHours;

    public DriverWorkload(String driverName, String licenseNo, String assignedVehicle, int completedLegs, int inTransitLegs, double totalDrivingHours) {
        this.driverName = driverName;
        this.licenseNo = licenseNo;
        this.assignedVehicle = assignedVehicle;
        this.completedLegs = completedLegs;
        this.inTransitLegs = inTransitLegs;
        this.totalDrivingHours = totalDrivingHours;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    public String getLicenseNo() {
        return licenseNo;
    }

    public void setLicenseNo(String licenseNo) {
        this.licenseNo = licenseNo;
    }

    public String getAssignedVehicle() {
        return assignedVehicle;
    }

    public void setAssignedVehicle(String assignedVehicle) {
        this.assignedVehicle = assignedVehicle;
    }

    public int getCompletedLegs() {
        return completedLegs;
    }

    public void setCompletedLegs(int completedLegs) {
        this.completedLegs = completedLegs;
    }

    public int getInTransitLegs() {
        return inTransitLegs;
    }

    public void setInTransitLegs(int inTransitLegs) {
        this.inTransitLegs = inTransitLegs;
    }

    public double getTotalDrivingHours() {
        return totalDrivingHours;
    }

    public void setTotalDrivingHours(double totalDrivingHours) {
        this.totalDrivingHours = totalDrivingHours;
    }
}
