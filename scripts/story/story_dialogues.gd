extends RefCounted
## Kịch bản Giai đoạn 1 (chỉ là dữ liệu). {player} được thay bằng đạo hiệu người chơi khi hiển thị.

const ELDER := "Trưởng Lão"
const FAIRY := "Tiên Trưởng"

## Hội thoại mở đầu với Trưởng Lão (hai chiều: người chơi chọn câu hỏi).
const ELDER_OPENING := {
	"start": {"speaker": ELDER, "text": "Ngươi đến rồi à, tân đệ tử. Ngồi xuống nghe lão kể đã.", "next": "hub"},
	"hub": {"speaker": ELDER, "text": "Ngươi muốn hỏi điều gì trước?", "choices": [
		{"text": "Thế giới tu tiên là thế nào?", "next": "world"},
		{"text": "Nghi thức thức tỉnh linh căn là gì?", "next": "rite"},
		{"text": "Ta đã sẵn sàng.", "next": "ready"},
	]},
	"world": {"speaker": ELDER, "text": "Tu tiên lấy việc hấp thu thiên địa linh khí làm gốc. Các tông môn ẩn trên núi cao, chỉ thu nhận người có linh căn. Người phàm vượt cảnh giới từng bước, càng lên cao càng khó.", "next": "hub", "end": true},
	"rite": {"speaker": ELDER, "text": "Người trẻ trong làng đều phải đặt tay lên đá đo linh căn. Đá sẽ phát sáng theo đúng hệ linh căn của ngươi. Tư chất càng hiếm, ánh sáng càng rực rỡ.", "next": "hub", "end": true},
	"ready": {"speaker": ELDER, "text": "Tốt. Hãy đứng yên ở đây, sẽ có người đến tuyển chọn đệ tử.", "end": true},
}

## Cảnh tiên trưởng đến làng: Trưởng Lão, Tiên Trưởng và người chơi.
const FAIRY_ARRIVAL := {
	"f1": {"speaker": ELDER, "text": "Tiên trưởng đã tới! Mời ngài vào làng.", "next": "f2"},
	"f2": {"speaker": FAIRY, "text": "Ta là người của Thanh Hà Tông, phụng mệnh tuyển chọn đệ tử ở các làng hạ giới. Hôm nay nơi này có người mang linh căn, ta đến để xem.", "next": "f3"},
	"f3": {"speaker": ELDER, "text": "Lão xin giới thiệu những người trẻ trong làng. Đây là {player}, người vừa được lão đưa đến để thức tỉnh linh căn.", "next": "f4"},
	"f4": {"speaker": FAIRY, "text": "Ta tuyên bố đợt tuyển chọn bắt đầu hôm nay. {player}, tên ngươi đã có trong danh sách khảo nghiệm. Hãy xếp hàng chờ đến lượt.", "choices": [
		{"text": "Đệ tử xin nghe lệnh.", "next": "f5"},
		{"text": "Đệ tử muốn biết thêm về tông môn.", "next": "f6"},
	]},
	"f6": {"speaker": FAIRY, "text": "Thanh Hà Tông nằm sau dãy núi phía Bắc, nơi linh khí dày đặc. Đệ tử nào vượt khảo nghiệm sẽ được dẫn lên núi tu hành.", "next": "f5"},
	"f5": {"speaker": FAIRY, "text": "Tốt. Hãy đợi ở đây, khi đến lượt, ta sẽ gọi tên.", "end": true},
}

## Tiên trưởng gọi tên người chơi sau khi đệ tử khảo nghiệm xong.
const SPIRIT_CALL := {
	"c1": {"speaker": FAIRY, "text": "Các đệ tử đã khảo nghiệm xong. Đạo hữu {player}, đến lượt ngươi. Hãy đến trước đá đo linh căn và nhấn E.", "end": true},
}
