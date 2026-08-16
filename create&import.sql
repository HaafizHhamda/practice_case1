BEGIN;

CREATE TABLE IF NOT EXISTS stg_users (
    user_id             UUID PRIMARY KEY,
    age                 SMALLINT,
    gender              VARCHAR(20),
    country             VARCHAR(20),
    city                VARCHAR(40),
    signup_date         DATE,
    income_level        VARCHAR(20),
    preferred_category  VARCHAR(30),
    loyalty_tier        VARCHAR(20)
);

COPY stg_users(user_id, age, gender, country, city, signup_date, income_level, preferred_category, loyalty_tier)
FROM 'C:/Users/Public/Documents/users.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

CREATE TABLE IF NOT EXISTS stg_products (
    product_id          UUID PRIMARY KEY,
    product_name        VARCHAR(100),
    product_description TEXT,
    category            VARCHAR(30),
    subcategory         VARCHAR(20),
    brand               VARCHAR(30),
    price               DECIMAL(6,2),
    rating_avg          DECIMAL(2,1),
    review_count        SMALLINT,
    stock_quantity      SMALLINT,
    date_added          DATE
);

COPY stg_products(product_id, product_name, product_description, category, subcategory, brand, price, rating_avg, review_count,stock_quantity,date_added)
FROM 'C:/Users/Public/Documents/products.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

CREATE TABLE IF NOT EXISTS stg_sessions (
    session_id          UUID PRIMARY KEY,
    user_id             UUID,
    start_time          TIMESTAMPTZ,
    device_type         VARCHAR(20),
    referrer_source     VARCHAR(30),
    is_converted        BOOLEAN,
    CONSTRAINT fk_stg_sessions_user
        FOREIGN KEY (user_id) REFERENCES stg_users(user_id)
);

COPY stg_sessions(session_id, user_id, start_time, device_type, referrer_source, is_converted)
FROM 'C:/Users/Public/Documents/sessions.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');


CREATE TABLE IF NOT EXISTS stg_interactions (
    interaction_id      UUID PRIMARY KEY,
    user_id             UUID,
    product_id          UUID,
    session_id          UUID,
    interaction_type    VARCHAR(20),
    timestamp           TIMESTAMPTZ,
    dwell_time_ms       INT,
    CONSTRAINT fk_stg_interactions_user
        FOREIGN KEY (user_id) REFERENCES stg_users(user_id),
    CONSTRAINT fk_stg_interactions_product
        FOREIGN KEY (product_id) REFERENCES stg_products(product_id),
    CONSTRAINT fk_stg_interactions_session
        FOREIGN KEY (session_id) REFERENCES stg_sessions(session_id)
);

COPY stg_interactions(interaction_id,user_id, product_id, session_id, interaction_type, timestamp, dwell_time_ms)
FROM 'C:/Users/Public/Documents/interactions.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

CREATE TABLE IF NOT EXISTS stg_purchases (
    purchase_id         UUID PRIMARY KEY,
    order_id            UUID,
    user_id             UUID,
    product_id          UUID,
    session_id          UUID,
    interaction_id      UUID,
    quantity            SMALLINT,
    unit_price          DECIMAL(6,2),
    total_amount        DECIMAL(8,2),
    order_date          TIMESTAMPTZ,
    CONSTRAINT fk_stg_purchases_user
        FOREIGN KEY (user_id) REFERENCES stg_users(user_id),
    CONSTRAINT fk_stg_purchases_product
        FOREIGN KEY (product_id) REFERENCES stg_products(product_id),
    CONSTRAINT fk_stg_purchases_session
        FOREIGN KEY (session_id) REFERENCES stg_sessions(session_id),
    CONSTRAINT fk_stg_purchases_interaction
        FOREIGN KEY (interaction_id) REFERENCES stg_interactions(interaction_id)
);

COPY stg_purchases(purchase_id,order_id,user_id, product_id, session_id, interaction_id, quantity, unit_price,total_amount,order_date)
FROM 'C:/Users/Public/Documents/purchases.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

CREATE TABLE IF NOT EXISTS stg_reviews (
    review_id           UUID PRIMARY KEY,
    user_id             UUID,
    product_id          UUID,
    purchase_id         UUID,
    rating              SMALLINT,
    title               VARCHAR(100),
    review_text         TEXT,
    review_date         TIMESTAMPTZ,
    CONSTRAINT fk_stg_reviews_user
        FOREIGN KEY (user_id) REFERENCES stg_users(user_id),
    CONSTRAINT fk_stg_reviews_product
        FOREIGN KEY (product_id) REFERENCES stg_products(product_id),
    CONSTRAINT fk_stg_reviews_purchase
        FOREIGN KEY (purchase_id) REFERENCES stg_purchases(purchase_id)
);
COPY stg_reviews(review_id,user_id, product_id, purchase_id, rating, title, review_text,review_date)
FROM 'C:/Users/Public/Documents/reviews.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

COMMIT;