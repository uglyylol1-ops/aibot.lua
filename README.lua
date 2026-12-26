# aibot.lua
aibot for mm2
<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>MM2 AI PRO</title>
<style>
*{box-sizing:border-box}
body{
 margin:0;background:#090b12;color:white;
 font-family:Arial;padding:18px
}
.app{max-width:500px;margin:auto}
h1{text-align:center;color:#a78bfa}
.card{
 background:#151927;border:1px solid #30364b;
 border-radius:16px;padding:16px;margin:14px 0
}
button{
 background:#7655e8;color:white;border:0;
 padding:12px;border-radius:10px;
 font-weight:bold;cursor:pointer
}
button.active{background:#16a085}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:10px}
input{
 width:100%;padding:13px;border-radius:10px;
 background:#090d18;color:white;border:1px solid #343b50
}
#chat{height:240px;overflow:auto}
.msg{background:#252b3d;padding:11px;margin:8px 0;border-radius:10px}
.small{color:#9299ad;font-size:12px}
</style>
</head>
<body>
<div class="app">
<h1>MM2 AI PRO</h1>
<p class="small" style="text-align:center">MULTI GAME EDITION</p>

<div class="card">
<h3>🎮 Выбор игры</h3>
<div class="grid">
<button onclick="game('MM2',this)" class="active">Murder Mystery 2</button>
<button onclick="game('MMV',this)">Murder Mystery V</button>
</div>
<p id="game">Текущая игра: MM2</p>
</div>

<div class="card">
<h3>👤 Выбор роли</h3>
<div class="grid">
<button onclick="role('Sheriff')">🔫 Sheriff</button>
<button onclick="role('Murderer')">🔪 Murderer</button>
<button onclick="role('Innocent')">🛡 Innocent</button>
</div>
<p id="role">Роль: не выбрана</p>
</div>

<div class="card">
<h3>🧠 AI STRATEGY</h3>
<p id="strategy">Выбери игру и роль.</p>
</div>

<div class="card">
<h3>💬 AI CHAT</h3>
<div id="chat">
<div class="msg">AI: Привет! Я готов помочь с MM2 и MMV.</div>
</div>
<br>
<input id="message" placeholder="Спроси что-нибудь...">
<br><br>
<button onclick="send()">Отправить</button>
</div>
</div>

<script>
let currentGame="MM2";
let currentRole="";

const strategies={
Sheriff:"Следи за движениями игроков, сохраняй дистанцию и тренируй точность.",
Murderer:"Используй укрытия, планируй маршруты и выбирай безопасные моменты для атаки.",
Innocent:"Избегай тупиков, следи за окружением и заранее планируй пути отхода."
};

function game(g,btn){
 currentGame=g;
 document.getElementById("game").textContent=
 "Текущая игра: "+g;
 document.querySelectorAll(".grid button").forEach(b=>{
  if(b.textContent.includes("Murder Mystery")) b.classList.remove("active");
 });
 btn.classList.add("active");
 update();
}

function role(r){
 currentRole=r;
 document.getElementById("role").textContent="Роль: "+r;
 update();
}

function update(){
 document.getElementById("strategy").textContent=
 currentRole?
 currentGame+": "+strategies[currentRole]:
 "Сначала выбери роль.";
}

function send(){
 const input=document.getElementById("message");
 const t=input.value.trim();
 if(!t)return;
 const chat=document.getElementById("chat");
 const user=document.createElement("div");
 user.className="msg";
 user.textContent="Ты: "+t;
 chat.appendChild(user);

 const ai=document.createElement("div");
 ai.className="msg";
 ai.textContent="AI: "+(
  currentRole?
  "Для "+currentGame+" за "+currentRole+
  ": "+strategies[currentRole]:
  "Выбери роль, и я подскажу стратегию."
 );
 chat.appendChild(ai);
 input.value="";
 chat.scrollTop=chat.scrollHeight;
}
</script>
</body>
</html>
