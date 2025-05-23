package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;


public enum AuditReportsTypes {




    Dhurva_Audit,
    Sales_Officer_Inspection,
    Monthly_GST_Certificate,
    Monthly_TDS_Certificate,
    Yearly_Professional_Tax,
    Income_Tax_Forms_and_Receipt,
    DU_Maintenance_Report,
    Electrical_Audit_Report;


    @Override
    public String toString() {
        return name().replace('_', ' ');
    }

}
