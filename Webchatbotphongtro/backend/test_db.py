import pyodbc

conn = pyodbc.connect(
    "DRIVER={ODBC Driver 17 for SQL Server};"
    "SERVER=DESKTOP-12K56S9\\SQLEXPRESS;"
    "DATABASE=ChatbotPhongTro;"
    "Trusted_Connection=yes;"
)

cursor = conn.cursor()

cursor.execute("SELECT RoomCode, RoomName, Price, Area, Status FROM Rooms")

rooms = cursor.fetchall()

print("Danh sach phong tro:")
print("-" * 50)

for room in rooms:
    print(f"Ma phong: {room.RoomCode}")
    print(f"Ten phong: {room.RoomName}")
    print(f"Gia: {room.Price:,.0f} VND/thang")
    print(f"Dien tich: {room.Area} m2")
    print(f"Trang thai: {room.Status}")
    print("-" * 50)

conn.close()