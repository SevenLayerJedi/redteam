<%@ Page Language="C#" %>
<%@ Import Namespace="System.Security.Principal" %>
<script runat="server">
    protected string display = "TERMINAL\nType help to begin.";

    protected void Page_Load(object sender, EventArgs e)
    {
        var identity = Context.User.Identity as WindowsIdentity;
        if (identity == null || !identity.IsAuthenticated ||
            !new WindowsPrincipal(identity).IsInRole(WindowsBuiltInRole.Administrator))
        {
            Response.StatusCode = 403;
            Response.SuppressContent = true;
            Context.ApplicationInstance.CompleteRequest();
            return;
        }

        if (!IsPostBack) return;

        string entered = (Request.Form["cmd"] ?? "").Trim();
        string command = entered.ToLowerInvariant();

        string answer;
        switch (command)
        {
            case "help":
                answer = "help  whoami  hostname  pwd  time  uptime  clear";
                break;
            case "whoami":
                answer = identity.Name;
                break;
            case "hostname":
                answer = Environment.MachineName;
                break;
            case "pwd":
                answer = Server.MapPath("~");
                break;
            case "time":
                answer = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss zzz");
                break;
            case "uptime":
                answer = TimeSpan.FromMilliseconds(
                    unchecked((uint)Environment.TickCount)).ToString(@"d\.hh\:mm\:ss");
                break;
            default:
                answer = "Unknown command. Type help.";
                break;
        }

        display = "> " + entered + "\n" + answer;
    }
</script>
<!doctype html>
<html lang="en">
<head runat="server">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>-+=:CBVM:=+- // Terminal</title>
<style>
    :root { color-scheme: dark; font-family: Consolas, "Courier New", monospace; }
    * { box-sizing: border-box; }
    body {
        margin: 0; min-height: 100vh; display: grid; place-items: center;
        background: radial-gradient(circle at center, #102119, #050a07 70%);
        color: #87ffab;
    }
    .terminal {
        width: min(900px, 94vw); min-height: 540px; overflow: hidden;
        border: 1px solid #2a7045; border-radius: 12px;
        background: #07100bea; box-shadow: 0 0 55px #00ff6622, inset 0 0 35px #00ff6609;
    }
    .bar {
        display: flex; align-items: center; gap: 9px; padding: 14px 18px;
        border-bottom: 1px solid #235638; background: #0c1a11;
        color: #70c78e; font-size: 12px; letter-spacing: .13em;
    }
    .dot { width: 9px; height: 9px; border-radius: 50%; background: #56e88a; box-shadow: 0 0 9px #56e88a; }
    .title { margin-left: 8px; }
    .screen { padding: 30px; }
    .banner { margin: 0 0 28px; color: #a8ffbf; font-size: clamp(18px, 3vw, 30px); letter-spacing: .16em; }
    pre { min-height: 270px; margin: 0; white-space: pre-wrap; overflow-wrap: anywhere; line-height: 1.65; }
    form { display: flex; align-items: center; gap: 12px; border-top: 1px solid #1e4930; padding-top: 18px; }
    .prompt { color: #43f779; }
    input {
        flex: 1; min-width: 0; border: 0; outline: 0; background: transparent;
        color: #b6ffc9; font: inherit; caret-color: #43f779;
    }
    input::placeholder { color: #4b805c; }
    button {
        border: 1px solid #32734a; border-radius: 5px; padding: 7px 13px;
        background: #12321e; color: #9bffb7; font: inherit; cursor: pointer;
    }
    button:hover { background: #1b4a2b; }
</style>
</head>
<body>
<main class="terminal">
    <div class="bar"><span class="dot"></span><span class="title">Terminal -+=:CBVM:=+-</span></div>
    <div class="screen">
        <h1 class="banner">SYSTEM ONLINE_</h1>
        <pre id="output"><%= Server.HtmlEncode(display) %></pre>
        <form method="post" id="terminalForm">
            <span class="prompt">root@cbvm:~$</span>
            <input name="cmd" id="cmd" autofocus autocomplete="off" spellcheck="false" placeholder="type help">
            <button type="submit">RUN ↵</button>
        </form>
    </div>
</main>
<script>
    const input = document.getElementById("cmd");
    input.focus();
    document.getElementById("terminalForm").addEventListener("submit", event => {
        if (input.value.trim().toLowerCase() === "clear") {
            event.preventDefault();
            document.getElementById("output").textContent = "";
            input.value = "";
            input.focus();
        }
    });
</script>
</body>
</html>
