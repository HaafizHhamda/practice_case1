import psycopg2
from config import load_config

def create_tables():
    """ Create tables in the PostgreSQL database"""
    commands = (
        """
        Create Table stg_users(
        	user_id 			uuid Primary key,
        	age					smallint,
        	gender				varchar(20),
        	country				varchar(20),
        	city				varchar(40),
        	signup_date			date,
        	income_level		varchar(20),
        	preferred_category	varchar(30),
        	loyalty_tier		varchar(20)

        )
        """,
        """
        Create Table stg_products(
        	product_id			uuid Primary key,
        	product_name		varchar(100),
        	product_description	text,
        	category			varchar(30),
        	subcategory			varchar(20),
        	brand				varchar(30),
        	price				decimal(6,2),
        	rating_avg			decimal(2,1),
        	review_count		smallint,
        	stock_quantity		smallint,
        	date_added			date

        )
        """,
        """ 
        Create Table stg_sessions(
        	session_id 		uuid Primary key,
        	user_id			uuid,
        	start_time		TIMESTAMPTZ,
        	device_type		varchar(20),
        	referrer_source	varchar(30),
        	is_converted	boolean,
        	CONSTRAINT fk_user
                FOREIGN KEY (user_id) 
                REFERENCES stg_users(user_id)
        )
        """,
        """
        Create Table stg_interactions(
        	interaction_id		uuid primary key,
        	user_id				uuid,
        	product_id			uuid,
        	session_id 			uuid,
        	interaction_type	varchar(20),
        	timestamp			timestamptz,
        	dwell_time_ms		int,
        	CONSTRAINT fk_user
                FOREIGN KEY (user_id) 
                REFERENCES stg_users(user_id),
        	CONSTRAINT fk_product
                FOREIGN KEY (product_id) 
                REFERENCES stg_products(product_id),
        	CONSTRAINT fk_session
                FOREIGN KEY (session_id) 
                REFERENCES stg_sessions(session_id)
        )
        """,
        """
        create table stg_purchases(
        	purchase_id			uuid primary key,
        	order_id			uuid,
        	user_id				uuid,
        	product_id			uuid,
        	session_id			uuid,
        	interaction_id		uuid,
        	quantity			smallint,
        	unit_price			decimal(6,2),
        	total_amount		decimal(8,2),
        	order_date			timestamptz,
        	constraint fk_user
        		foreign key	(user_id)
        		references stg_users(user_id),
        	constraint fk_product
        		foreign key	(product_id)
        		references stg_products(product_id),
        	constraint fk_session
        		foreign key	(session_id)
        		references stg_sessions(session_id),
        	constraint fk_interaction
        		foreign key	(interaction_id)
        		references stg_interactions(interaction_id)


        )
        """,
        """
        create table stg_reviews(
        	review_id			uuid primary key,
        	user_id				uuid,
        	product_id			uuid,
        	purchase_id			uuid,
        	rating				smallint,
        	title				varchar(100),
        	review_text			text,
        	review_date			timestamptz,
        	constraint fk_user
        		foreign key (user_id)
        		references stg_users(user_id),
        	constraint fk_product
        		foreign key (product_id)
        		references stg_products(product_id),
        	constraint fk_purchase
        		foreign key (purchase_id)
        		references stg_purchases(purchase_id)

        )
        """
    )
    try:
        config = load_config()
        with psycopg2.connect(**config) as conn:
            with conn.cursor() as cur:
                # execute the CREATE TABLE statement
                for command in commands:
                    cur.execute(command)
    except (Exception, psycopg2.DatabaseError) as error:
        print(error)

if __name__ == '__main__':
    create_tables()