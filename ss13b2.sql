delimiter //

create trigger before_appointments_update
before update on appointments
for each row
begin
    -- lỗi logic: dùng new thay vì old khiến toàn bộ hệ thống bị "tê liệt"
    if new.status = 'Completed' then
        signal sqlstate '45000'
        set message_text = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    end if;
end //

delimiter ;

update appointments
set status = 'Completed'
where appointment_id = 104;

-- giải thích:
-- phải dùng old.status vì cần kiểm tra trạng thái cũ trong database để biết lịch khám đó đã từng completed hay chưa.
-- nếu dùng new.status thì mọi update thành 'Completed' đều bị chặn, kể cả cập nhật hợp lệ.

-- cách sửa:

drop trigger if exists before_appointments_update;

delimiter //

create trigger before_appointments_update
before update on appointments
for each row
begin
    if old.status = 'Completed' then
        signal sqlstate '45000'
        set message_text = 'Lỗi: Không được phép cập nhật lịch khám đã Completed';
    end if;
end //

delimiter ;