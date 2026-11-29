const chatForm = document.getElementById("chatForm");
const userInput = document.getElementById("userInput");
const chatMessages = document.getElementById("chatMessages");

function addMessage(text, sender) {
    const message = document.createElement("div");

    message.classList.add("message", sender);
    message.textContent = text;

    chatMessages.appendChild(message);

    chatMessages.scrollTop = chatMessages.scrollHeight;
}

chatForm.addEventListener("submit", function(event) {
    event.preventDefault();

    const question = userInput.value.trim();

    if (question === "") {
        return;
    }

    addMessage(question, "user");

    userInput.value = "";

    // Gửi câu hỏi đến Backend FastAPI
    fetch("http://127.0.0.1:8000/chat", {
    method: "POST",
    headers: {
        "Content-Type": "application/json"
    },
    body: JSON.stringify({
        message: question
    })
})
.then(response => {
    if (!response.ok) {
        throw new Error("Lỗi HTTP: " + response.status);
    }
    return response.json();
})
.then(data => {
    addMessage(data.reply, "bot");
})
.catch(error => {
    console.error(error);
    addMessage("Không thể kết nối đến Backend!", "bot");
});
});