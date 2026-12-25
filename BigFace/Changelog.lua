
BIGFACE_VERSION = "1.12.0023";

function BigFaceChangelog_ah()
	BIGFACE_CHANGELOG1 = "<HTML><BODY>";
end

function BigFaceChangelog_at(title)
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<BR/><H1>" .. title .. "</H1>";
end

function BigFaceChangelog_ar(title, details)
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>|cff00e0e0" .. title .. "|r：" .. details .. "</P>";
end

function BigFaceChangelog_af()
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "</BODY></HTML>";
end

BigFaceChangelog_ah();
BigFaceChangelog_at("2026.12.25");
BigFaceChangelog_at("大脸插件圣诞新版回归");
BigFaceChangelog_at("一切脱库 一切无命令 一切菜单化 一切本地化");
BigFaceChangelog_af();

function BigFaceChangelog_Register()
	local font1 = {};
	font1.inherits = MasterFont;
	font1.path = "Fonts\\FZXHLJW.TTF";
	font1.height = 15;
	font1.color = {r = 0.8828125, g = 0.84765625, b = 0.6875};

	local font2 = {};
	font2.inherits = MasterFont;
	font2.path = "Fonts\\FZXHLJW.TTF";
	font2.height = 18;
	font2.color = {r = 1.0, g = 0.82, b = 0.09765625};

	local font3 = {};
	font3.inherits = MasterFont;
	font3.path = "Fonts\\FZXHLJW.TTF";
	font3.height = 18;
	font3.color = {r = 0.0, g = 1.0, b = 0.0};

	local font4 = {};
	font4.inherits = MasterFont;
	font4.path = "Fonts\\FZLBJW.TTF";
	font4.height = 15;
	font4.color = {r = 1.0, g = 0.82, b = 0.09765625};

	local callbacks = {};
	callbacks.OnLinkClick = function(linkType, linkContent)
	end

	BigFaceReader_RegisterBook("更新日志", "BIGFACE_CHANGELOG", true, font1, font2, font3, font4, callbacks);
end

BigFaceChangelog_Register();
