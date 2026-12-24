-- MaruHub direct loader: bỏ qua key UI HaoBlox, dùng đúng Key/id do script HaoBlox tự gán
local genv = (type(getgenv) == "function" and getgenv()) or _G
genv.Key = "MARU-3ff94915c1-7jqe1-ka2jy"
genv.id = "1571001512401043466"
loadstring(game:HttpGet("https://cdn.maruhub.online/s/mobile"))()
