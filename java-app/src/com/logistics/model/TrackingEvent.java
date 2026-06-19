package com.logistics.model;

import java.sql.Timestamp;

public class TrackingEvent {
    private Timestamp eventTime;
    private String status;
    private String location;
    private String note;

    public TrackingEvent(Timestamp eventTime, String status, String location, String note) {
        this.eventTime = eventTime;
        this.status = status;
        this.location = location;
        this.note = note;
    }

    public Timestamp getEventTime() {
        return eventTime;
    }

    public void setEventTime(Timestamp eventTime) {
        this.eventTime = eventTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }
}
