create database customers_managent;
drop database customers_manage;
use customers_managent;
create table Customers(
customer_id VARCHAR(10) PRIMARY KEY ,
full_name  VARCHAR(50) not null,
phone_number VARCHAR(15)  NOT NULL UNIQUE,
email VARCHAR(50) not null,
join_date datetime NOT NULL DEFAULT( CURRENT_DATE)

);
create table Insurance_Packages(

package_id VARCHAR(10) PRIMARY KEY ,
package_name VARCHAR(15) not null check (package_name in ('Sức khỏe ' ,'Ô tô'  ,'Nhân thọ' , 'Du lịch' ,' Tai nạn')),
max_limit   int not null  CHECK (max_limit > 0),
base_premium int  NOT NULL CHECK (base_premium > 0)

);
create table Policies(
policy_id varchar(10) primary key ,
customer_id varchar(10) not null ,

 CONSTRAINT fk_pol_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),
package_id varchar(10) not null ,
 CONSTRAINT fk_pol_package 
        FOREIGN KEY (package_id)
        REFERENCES Insurance_Packages(package_id),

start_date date NOT NULL ,
end_date date NOT NULL CHECK( end_date > start_date) ,
status varchar(15) NOT NULL CHECK  (status in('Active', 'Expired', 'Cancelled'))

);
create table Claims(
claim_id  VARCHAR(10) PRIMARY KEY,
policy_id VARCHAR(10) not null,
claim_date datetime NOT NULL DEFAULT (CURRENT_DATE),
claim_amount int NOT NULL CHECK (claim_amount > 0),
status varchar(15) NOT NULL DEFAULT 'Pending' CHECK ( status in ('Pending','Approved','Rejected')),
foreign key (policy_id) references  Policies( policy_id)
);
create table  Claim_Processing_Log (
log_id  VARCHAR(10) PRIMARY KEY,
claim_id VARCHAR(10)  not null ,
foreign key (claim_id) references  Claims( policy_id),
action_detail TEXT NOT NULL ,
recorded_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
processor varchar(10) NOT NULL

);

insert into Customers (customer_id,full_name,phone_number,email,join_date)
values('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into Insurance_Packages ( package_id,
package_name,
max_limit,
base_premium

)
values
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1.000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);
insert into Policies (policy_id,customer_id,package_id,start_date,end_date,status)
values('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG05','2026-01-01','2027-01-01','Active');
insert into Claims (claim_id,policy_id,claim_date,claim_amount,status)
values('CLM901','POL102','2024-06-15',  12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM905','POL102','2024-06-15',120000000,'Approved');
insert into Claim_Processing_Log (log_id,claim_id,action_detail,recorded_at,processor)
values
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');
--  Viết câu lệnh tăng phí bảo hiểm cơ bản (base_premium) thêm 15% cho các gói bảo hiểm có hạn mức chi trả (max_limit) trên 500.000.000 VNĐ.
update Insurance_Packages
set base_premium=base_premium*1.15
where max_limit > 500000000;
-- Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày '2025-06-20'.

delete from Claim_Processing_Log
where recorded_at <'2025-06-20';
-- Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc (end_date) trong năm 2026.
select * from Policies
where status ='Active' and end_date between '2026-01-01' and '2026-31-12';
-- Lấy thông tin khách hàng (họ tên, email) có tên chứa chữ 'Hoang' và tham gia bảo hiểm từ năm 2025 trở lại đây.
select full_name ,email from customers 
where full_name like '%Hoang%' and join_date > '2025-01-01';
-- Sắp xếp claim_amount giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
select * from Claims
order by claim_amount
limit 3 offset 1;
--  Sử dụng LEFT JOIN để hiển thị cả hợp đồng chưa có yêu cầu bồi thường. Kết quả gồm: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng, Số tiền bồi thường (NULL nếu chưa có).
select c.full_name ,i.package_name,p.start_date,c.claim_amount from customers c
left join Insurance_Packages i 
on c.customer_id=i.customer_id
left join Policies p
on i.package_id=p.package_id
left join Claims cl
on p.policy_id=cl.policy_id
;
-- Thống kê tổng số tiền bồi thường đã chi trả (status = 'Approved') cho từng khách hàng. Chỉ hiển thị những người có tổng chi trả > 50.000.000 VNĐ.
select c.full_name , cl.sum(claim_amount) as 'Total' from customers c
join Policies p
on c.customer_id=pcustomer_id
join Claims cl
on  p.policy_id=cl.policy_id
where status =  'Approved' 
group by c.full_name,c.customer_id
having cl.sum(claim_amount)> 50000000;
--  Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
select i.Package_Name ,count(p.Customer_ID) as'Total_register' from Insurance_Packages i
join  Policies p
on i.Package_ID=p.Package_ID
group by i.Package_Name,i.Package_ID;


--  Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
create index  idx_policy_status_date on Policies (status , start_date);
--  Tạo View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, Tổng phí bảo hiểm định kỳ phải trả.
create view  vw_customer_summary as
select c.full_name, count(p.Policy_ID) , sum(i.Base_Premium) 
from customers c
join Policies p
on c.customer_id=p.customer_id
join Insurance_Packages i
on p.package_id=i.package_id
group by c.full_name,c.customer_id;




-- Viết Trigger tên trg_after_claim_approved.
delimiter \\
create trigger trg_after_claim_approved
after update 
on Claims
for each row 
begin 
if new.status ='Approved' and old.status <> 'Approved'
then 
insert into  Claim_Processing_Log (Log_ID,
Claim_ID,
Action_Detail,
Recorded_At,
Processor

)
values('L005',new.Claim_ID,'Payment processed to customer','Accountant_01');
end if;
end \\

delimiter ;
-- Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.
delimiter \\ 
create trigger prevent_delete
before delete 
on  Policies
for each row 
begin
if status = 'Active' 
then 
signal sqlstate '45000'
set message_text ='Khong the xoa vi hop dong da active';
end if;
end \\
delimiter ;
-- Viết Stored Procedure sp_check_claim_limit
delimiter \\  
create procedure sp_check_claim_limit (in p_claim_id varchar(10), out message varchar(50))
begin
declare  v_claim_amount int;
declare v_max_limit int ;
select c.claim_amount into  v_claim_amount
where claim_id=p_claim_id;


select i.Max_Limit into v_max_limit 
from Claims c 
join Policies p 
on c.Claim_ID=p.Claim_ID
join Insurance_Packages i 
on p.Package_ID=i.Package_ID
where claim_id=p_claim_id ;
 if v_claim_amount > v_max_limit 
 then 
 select 'Exceeded';
 end if;
if claim_amount <= max_limit
then 
select 'Valid'  ;

end if;
 end\\
 delimiter ;
