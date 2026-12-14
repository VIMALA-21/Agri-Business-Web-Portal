CREATE TABLE agri_products (
    product_id NUMBER PRIMARY KEY,
    product_name VARCHAR2(100),
    category VARCHAR2(50),
    product_type VARCHAR2(30),
    price NUMBER(10,2),
    dosage_guide VARCHAR2(255)
);

CREATE TABLE agri_orders (
    order_id NUMBER PRIMARY KEY,
    farmer_name VARCHAR2(100),
    product_name VARCHAR2(100),
    quantity NUMBER,
    total_amount NUMBER(10,2)
);
