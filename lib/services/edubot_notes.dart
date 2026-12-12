// Các bài tóm tắt soạn sẵn, dùng khi chưa kết nối Gemini.
// Chỉ hiện khi câu hỏi nhắc đúng chủ đề, không dùng để trả lời thay câu hỏi khác.

class StudyNote {
  final List<String> topics;
  final String text;
  const StudyNote(this.topics, this.text);
}

const List<StudyNote> studyNotes = [
  StudyNote(
    ['đạo hàm', 'dao ham', 'cực trị', 'đồng biến', 'nghịch biến'],
    '''**Đạo hàm và khảo sát hàm số**

1. **Ý nghĩa**
• f'(x) cho biết tốc độ biến thiên của hàm số tại điểm x.
• f'(x) > 0 trên khoảng (a; b): hàm số đồng biến.
• f'(x) < 0 trên khoảng (a; b): hàm số nghịch biến.
• f'(x) đổi dấu khi qua x₀ (và hàm số liên tục tại x₀): x₀ là điểm cực trị.

2. **Đạo hàm bậc hai**, khi f'(x₀) = 0
• f''(x₀) > 0: x₀ là điểm cực tiểu.
• f''(x₀) < 0: x₀ là điểm cực đại.

3. **Công thức cơ bản**
• (xⁿ)' = n·xⁿ⁻¹, ví dụ (x³)' = 3x²
• (sin x)' = cos x; (cos x)' = −sin x
• (eˣ)' = eˣ; (ln x)' = 1/x
• (u·v)' = u'v + uv'; (u/v)' = (u'v − uv') / v²

**Mẹo**: với hàm bậc ba, dùng chức năng giải phương trình bậc hai của máy tính để tìm nghiệm của y' = 0, rồi lập bảng xét dấu.''',
  ),
  StudyNote(
    ['dao động', 'li độ', 'con lắc'],
    '''**Dao động điều hòa**

1. **Phương trình**: x = A·cos(ωt + φ)
• x: li độ; A: biên độ (A > 0)
• ω: tần số góc (rad/s), ω = 2πf = 2π/T
• φ: pha ban đầu, tại t = 0

2. **Vận tốc và gia tốc**
• v = −ωA·sin(ωt + φ): sớm pha π/2 so với li độ. Tốc độ lớn nhất là ωA, khi qua vị trí cân bằng.
• a = −ω²x: ngược pha với li độ, luôn hướng về vị trí cân bằng. Độ lớn lớn nhất là ω²A, ở hai biên.

3. **Công thức độc lập với thời gian**
• x² + v²/ω² = A²
• v²/ω² + a²/ω⁴ = A²''',
  ),
  StudyNote(
    ['este', 'lipit', 'xà phòng hóa', 'xà phòng hoá'],
    '''**Este và lipit**

1. **Este no, đơn chức, mạch hở**
• Công thức chung: CₙH₂ₙO₂ (n ≥ 2)
• Xà phòng hóa: RCOOR' + NaOH → RCOONa + R'OH. Đây là phản ứng một chiều.

2. **Trường hợp đặc biệt hay gặp**
• Este của phenol: RCOOC₆H₅ + 2NaOH → RCOONa + C₆H₅ONa + H₂O. Tỉ lệ 1 : 2, tạo hai muối và nước, không tạo ancol.
• Este tạo anđehit: CH₃COOCH=CH₂ + NaOH → CH₃COONa + CH₃CHO

**Cách giải nhanh**: dùng bảo toàn khối lượng, m(este) + m(NaOH) = m(chất rắn) + m(ancol). Với este của phenol thì thay ancol bằng nước.''',
  ),
  StudyNote(
    ['nghị luận', 'dàn ý'],
    '''**Hướng dẫn làm bài nghị luận văn học & dàn ý tác phẩm**

**Dàn ý cấu trúc chuẩn bài làm Nghị luận Văn học đạt 8.0+:**

1. **Mở bài (3 - 5 dòng)**:
   • Dẫn dắt tác giả, phong cách nghệ thuật, hoàn cảnh sáng tác và giới thiệu vấn đề nghị luận trong đề bài.
2. **Thân bài**:
   • **Khái quát chung**: Tóm tắt ngắn gọn vị trí đoạn trích trong tác phẩm.
   • **Luận điểm 1**: Phân tích nội dung và hình ảnh bề nổi của đoạn thơ/văn.
   • **Luận điểm 2**: Khai thác tầng sâu tư tưởng nhân văn, hiện thực và thông điệp mà nhà văn gửi gắm.
   • **Đặc sắc nghệ thuật**: Ngôn ngữ, nhịp điệu, biện pháp tu từ, điểm nhìn trần thuật.
   • **Đánh giá mở rộng (Điểm cộng)**: Liên hệ với tác phẩm cùng đề tài hoặc phong cách thời đại.
3. **Kết bài**:
   • Khẳng định lại giá trị trường tồn của tác phẩm và dư âm trong lòng độc giả.

**Mẹo**: Bài nghị luận xã hội (200 chữ) cần đi thẳng vào vấn đề: Giải thích (1 câu) → Bàn luận/Dẫn chứng thực tế (3 câu) → Phản biện/Mở rộng (1 câu) → Bài học hành động bản thân (1 câu).''',
  ),
  StudyNote(
    ['câu điều kiện', 'câu bị động', 'passive voice'],
    '''**Kiến thức tiếng Anh: tổng hợp câu điều kiện & câu bị động**

1. **Ba loại câu điều kiện trọng tâm**:
   • **Loại 1 (Có thể xảy ra ở hiện tại/tương lai)**:
     `If + S + V(hiện tại đơn), S + will / can + V(nguyên mẫu)`
   • **Loại 2 (Không có thật ở hiện tại)**:
     `If + S + V-ed / V2 (to be dùng 'were'), S + would / could + V(nguyên mẫu)`
   • **Loại 3 (Không có thật trong quá khứ)**:
     `If + S + had + V3/ed, S + would have + V3/ed`

2. **Quy tắc chuyển Câu Bị Động (Passive Voice)**:
   • Chủ động: `S + V + O`
   • Bị động: `S (chính là O) + be + V3/ed + (by O)`
   *(Động từ "be" chia đúng thì của câu chủ động ban đầu).*

**Mẹo làm bài trắc nghiệm nhanh**:
Khi làm bài điền từ, hãy nhìn trước và sau chỗ trống: nếu thấy mạo từ (a/an/the) thì sau đó thường là Danh từ; nếu thấy tính từ thì bổ nghĩa cho danh từ đứng sau nó!''',
  ),
  StudyNote(
    ['trắc nghiệm', 'chiến thuật làm bài', 'phân bổ thời gian', 'mẹo làm bài'],
    '''**Chiến thuật làm 40 câu trắc nghiệm trong 50 phút (THPT Quốc gia)**

1. **Chiến lược 3 vòng làm bài chuẩn**:
   • **Vòng 1 (15 phút đầu - 25 câu nhận biết/thông hiểu)**: Đọc đến đâu khoanh chắc đến đó. Không được phép để mất điểm ở 25 câu đầu!
   • **Vòng 2 (20 phút tiếp theo - 10 câu vận dụng)**: Giải quyết các câu cần tính toán 2-3 bước. Nếu bị nghẽn quá 2 phút, đánh dấu lại và chuyển câu ngay.
   • **Vòng 3 (10 phút cuối - 5 câu vận dụng cao & rà soát)**: Dùng phương pháp loại trừ, thử đáp án ngược hoặc bấm máy tính Casio.
   • **5 phút cuối cùng**: Kiểm tra phiếu tô, đảm bảo tô kín ô chì, không bỏ sót bất kỳ câu nào!

2. **Quy tắc vàng chống khoanh bừa**:
   • Luôn loại bỏ ngay 2 đáp án vô lý nhất (ví dụ đơn vị sai, giá trị âm trong khi đại lượng luôn dương).
   • Khi chỉ còn 2 đáp án 50/50, hãy tin vào trực giác lần đầu đọc đề.

3. **Chăm sóc sức khỏe mùa thi**:
   • Ngủ đủ 6 - 7 tiếng mỗi đêm trước ngày thi. Đừng thức trắng đêm trước ngày thi.''',
  ),
  StudyNote(
    ['chọn ngành', 'chọn trường', 'tổ hợp', 'khối thi', 'a00', 'a01', 'b00', 'c00', 'd01'],
    '''**Tư vấn định hướng khối thi & ngành nghề đại học**

1. **Các tổ hợp xét tuyển phổ biến nhất**:
   • **Khối A00**: Toán, Vật lý, Hóa học (Thế mạnh: CNTT, Trí tuệ nhân tạo, Kỹ thuật cơ điện tử, Xây dựng).
   • **Khối A01**: Toán, Vật lý, Tiếng Anh (Thế mạnh: Khoa học máy tính, Logistics, Kinh doanh quốc tế).
   • **Khối B00**: Toán, Hóa học, Sinh học (Thế mạnh: Y đa khoa, Dược học, Răng Hàm Mặt, Công nghệ sinh học).
   • **Khối D01**: Toán, Ngữ văn, Tiếng Anh (Thế mạnh: Tài chính - Ngân hàng, Marketing, Luật kinh tế, Ngoại thương).
   • **Khối C00**: Ngữ văn, Lịch sử, Địa lí (Thế mạnh: Báo chí, Sư phạm, Truyền thông đa phương tiện, Xã hội học).

2. **Nguyên tắc chọn ngành chọn trường thông minh**:
   • **Sở thích & Năng lực thực tế**: Đừng chọn ngành chỉ vì trào lưu mà hãy chọn môn học bạn có thể ngồi học 6 - 8 tiếng không chán.
   • **Chiến thuật đặt nguyện vọng**:
     - *Nhóm 1 (Mơ ước)*: Cao hơn điểm dự kiến của bạn 1.0 - 1.5 điểm.
     - *Nhóm 2 (Vừa sức)*: Bằng đúng điểm thi thử trung bình của bạn.
     - *Nhóm 3 (An toàn)*: Thấp hơn điểm của bạn 1.5 - 2.0 điểm để chắc chắn đỗ đại học.

Chúc bạn có định hướng vững vàng và đạt kết quả cao nhất!''',
  ),
];
