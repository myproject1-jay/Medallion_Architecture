DELIMITER $$
CREATE PROCEDURE silver.load_order_details
BEGIN
     DROP TABLE IF EXISTS silver.final_order_details;
	 CREATE TABLE silver.final_order_details
     (      order_id VARCHAR(30), 
            order_date DATE, 
            order_status VARCHAR(9), 
            payment_date DATE, 
            refund_requested_date DATE, 
            refund_completed_date DATE, 
            refund_reason VARCHAR (30), 
            refund_payment_method VARCHAR(25), 
            currency VARCHAR(10), 
            traffic_source VARCHAR(15), 
            device_type VARCHAR(15), 
            payment_method VARCHAR(15), 
            revenue_gross DECIMAL(10,2), 
            tax DECIMAL(10,2), 
            discount DECIMAL(10,2), 
            revenue_net DECIMAL(10,2), 
            status VARCHAR(15), 
            partial_refund VARCHAR(15),
            last_load_date DATETIME
            );
          INSERT INTO silver.final_order_details
     (
            order_id, 
            order_date, 
            order_status, 
            payment_date, 
            refund_requested_date, 
            refund_completed_date, 
            refund_reason, 
            refund_payment_method, 
            currency, 
            traffic_source, 
            device_type, 
            payment_method, 
            revenue_gross, 
            tax, 
            discount, 
            revenue_net, 
            status, 
            partial_refund,
            last_load_date
     )
	        select 
            o.order_id, 
            cast(o.order_ts as date) as order_date, 
            o.order_status,
            cast(p.payment_ts as date) as payment_date,
            cast(r.refund_ts as date) as refund_requested_date, 
            cast(r.refund_completed_ts as date) as refund_completed_date, 
            r.refund_reason,
            r.payment_method as refund_payment_method,
            o.currency, 
            o.traffic_source, 
            o.device_type, 
            o.payment_method, 
            round(i.revenue_gross, 2) as revenue_gross, 
            round(i.tax, 2) as tax,
            round(i.discount, 2) as discount, 
            round(i.revenue_net, 2) as revenue_net, 
            i.status,
            case 
            when r.partial_refund = 0 then 'No'
            when r.partial_refund = 1 then 'Yes'
            else 'unknown'
            end as partial_refund,
            now()
            from project1.orders o
            left join project1.invoices i on o.order_id = i.order_id
            left join project1.payments p on o.order_id = p.order_id
            left join project1.refunds r on o.order_id = r.order_id
            left join project1.shipments s on o.order_id = s.order_id;
END $$
DELIMITER;