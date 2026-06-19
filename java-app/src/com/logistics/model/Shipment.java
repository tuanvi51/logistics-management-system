package com.logistics.model;

public class Shipment {
    private String id;
    private String status;
    private double weight;
    private String destination;

    public Shipment(String id, String status, double weight, String destination) {
        this.id = id;
        this.status = status;
        this.weight = weight;
        this.destination = destination;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public double getWeight() {
        return weight;
    }

    public void setWeight(double weight) {
        this.weight = weight;
    }

    public String getDestination() {
        return destination;
    }

    public void setDestination(String destination) {
        this.destination = destination;
    }
}
