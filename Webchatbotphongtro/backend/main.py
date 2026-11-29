
import os
import re
import pyodbc
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from google import genai
from dotenv import load_dotenv

env_path = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", ".env")
)



load_dotenv(dotenv_path=env_path, override=True)

client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
#hàm kết nối DB
def get_db_connection():
    conn = pyodbc.connect(
        "DRIVER={ODBC Driver 17 for SQL Server};"
        "SERVER=DESKTOP-12K56S9\\SQLEXPRESS;"
        "DATABASE=ChatbotPhongTro;"
        "Trusted_Connection=yes;"
    )

    return conn
#Hàm lấy thông tin từ DB
def get_all_rooms():
    conn = get_db_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT RoomCode, RoomName, Price, Area,
               MaxOccupants, Address, Status, Description
        FROM Rooms
    """)

    rows = cursor.fetchall()

    rooms = []

    for row in rows:
        room = {
            "RoomCode": row.RoomCode,
            "RoomName": row.RoomName,
            "Price": row.Price,
            "Area": row.Area,
            "MaxOccupants": row.MaxOccupants,
            "Address": row.Address,
            "Status": row.Status,
            "Description": row.Description
        }

        rooms.append(room)

    conn.close()

    return rooms

# Hàm tìm phòng trống có giá thấp hơn mức giá yêu cầu
def get_rooms_under_price(max_price):
    # Mở kết nối đến SQL Server
    conn = get_db_connection()

    # Tạo cursor để thực hiện câu lệnh SQL
    cursor = conn.cursor()

    # Tìm phòng có giá dưới mức yêu cầu và còn trống
    cursor.execute("""
        SELECT RoomCode, RoomName, Price, Area,
               MaxOccupants, Address, Status, Description
        FROM Rooms
        WHERE Price < ?
        AND Status = N'Còn trống'
    """, max_price)

    # Lấy các phòng thỏa mãn điều kiện
    rows = cursor.fetchall()

    # Tạo danh sách lưu kết quả
    rooms = []

    # Chuyển từng dòng dữ liệu thành Dictionary
    for row in rows:
        room = {
            "RoomCode": row.RoomCode,
            "RoomName": row.RoomName,
            "Price": row.Price,
            "Area": row.Area,
            "MaxOccupants": row.MaxOccupants,
            "Address": row.Address,
            "Status": row.Status,
            "Description": row.Description
        }

        # Thêm phòng phù hợp vào danh sách
        rooms.append(room)

    # Đóng kết nối Database
    conn.close()

    # Trả về danh sách phòng phù hợp
    return rooms

# Hàm nhận diện mức giá tối đa từ câu hỏi người dùng
def extract_max_price(message):

    # Tìm số tiền có đơn vị triệu, ví dụ: 3 triệu, 2.5 triệu, 3tr
    match = re.search(
        r'(\d+(?:[.,]\d+)?)\s*(triệu|tr)',
        message.lower()
    )

    # Nếu tìm thấy mức giá theo đơn vị triệu
    if match:
        # Chuyển dấu phẩy thành dấu chấm để Python đọc số thập phân
        number = match.group(1).replace(",", ".")

        # Chuyển số tiền triệu thành VND
        max_price = float(number) * 1000000

        # Trả về mức giá tối đa
        return max_price

    # Tìm số tiền viết đầy đủ, ví dụ: 3000000 hoặc 3.000.000
    match = re.search(
        r'(\d{1,3}(?:[.,]\d{3})+|\d{6,})',
        message
    )

    # Nếu tìm thấy số tiền viết đầy đủ
    if match:
        # Loại bỏ dấu chấm và dấu phẩy
        number = match.group(1).replace(".", "").replace(",", "")

        # Chuyển thành số nguyên
        return int(number)

    # Nếu không nhận diện được mức giá
    return None


app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"]
)
@app.get("/")
def home():
    return {"message": "Backend Chatbot dang hoat dong!"}






class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
def chat(request: ChatRequest):
      # Nhận diện mức giá tối đa từ câu hỏi người dùng
    max_price = extract_max_price(request.message)

    # Nếu người dùng có yêu cầu mức giá cụ thể
    if max_price is not None:
        # Lấy phòng còn trống và có giá dưới mức yêu cầu
        rooms = get_rooms_under_price(max_price)

    # Nếu không nhận diện được mức giá
    else:
        # Lấy toàn bộ dữ liệu phòng trọ
        rooms = get_all_rooms()

    # Chuyển dữ liệu phòng trọ thành văn bản để AI có thể đọc
    room_data = ""

    # Duyệt từng phòng và tạo nội dung thông tin phòng
    for room in rooms:
        room_data += (
            f"Mã phòng: {room['RoomCode']}\n"
            f"Tên phòng: {room['RoomName']}\n"
            f"Giá thuê: {room['Price']:,.0f} VNĐ/tháng\n"
            f"Diện tích: {room['Area']} m2\n"
            f"Số người tối đa: {room['MaxOccupants']}\n"
            f"Địa chỉ: {room['Address']}\n"
            f"Trạng thái: {room['Status']}\n"
            f"Mô tả: {room['Description']}\n\n"
        )
    response = client.models.generate_content(
        model="gemini-3.5-flash-lite",
         # Gửi câu hỏi người dùng và dữ liệu phòng trọ cho Gemini
            contents=f"""
            Bạn là chatbot tư vấn phòng trọ.

            Hãy trả lời câu hỏi của người dùng dựa trên dữ liệu
            phòng trọ được cung cấp bên dưới.

            Quy tắc:
            - Chỉ sử dụng thông tin có trong dữ liệu.
            - Không tự bịa giá phòng, địa chỉ hoặc thông tin phòng.
            - Nếu không có phòng phù hợp, hãy nói rõ không tìm thấy.
            - Chỉ giới thiệu phòng có trạng thái Còn trống.
            - Trả lời bằng tiếng Việt, rõ ràng và thân thiện.

            DỮ LIỆU PHÒNG TRỌ:
            {room_data}

            CÂU HỎI NGƯỜI DÙNG:
            {request.message}
            """
    )

    return {
        "reply": response.text
    }
