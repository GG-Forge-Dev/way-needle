-- Textos en inglés, español y portugués. El idioma sale del cliente;
-- cualquier otro idioma usa el inglés.
local _, ns = ...

local locale = GetLocale()
-- 1 inglés, 2 español, 3 portugués.
ns.LANG = (locale == "esES" or locale == "esMX") and 2
    or (locale == "ptBR" or locale == "ptPT") and 3
    or 1

local TEXTS = {
    -- Inglés
    {
        DEVELOPED = "Developed by GG Forge",
        BUTTON_TIP = "The button next to the minimap that opens this window. Without it, use the chat command.",
        CLEAR_TIP = "The arrow disappears by itself when you reach the spot.",
        SOUND_TIP = "Plays a short sound when you reach the spot.",
        LOCKED_TIP = "The arrow can no longer be dragged by accident. Uncheck it to move it.",
        COPY = "Ctrl+C to copy, Escape to close",
        BUTTON = "Minimap button",
        CLICK = "Click: options",
        WELCOME = "ready. Type /way 50 50 or Ctrl+click the map, and follow the arrow.",
        HOW = "/way 42.5 61.3 name\n/way Zone 42.5 61.3\n/way clear, or right-click the arrow, removes it.\nCtrl+click on the map also works.",
        CLEAR = "Remove the pin when I arrive",
        SOUND = "Play a sound when I arrive",
        LOCKED = "Lock the arrow in place",
        YARDS = "%d yd",
        FAR = "Another continent",
        SET = "arrow to %s (%.1f, %.1f).",
        ARRIVED = "you have arrived.",
        BAD = "I did not understand that. Example: /way 42.5 61.3",
        NO_ZONE = "I cannot find the zone \"%s\".",
        NO_PIN = "the game does not allow pins on this map.",
    },
    -- Español
    {
        DEVELOPED = "Desarrollado por GG Forge",
        BUTTON_TIP = "El botón junto al minimapa que abre esta ventana. Sin él, usa el comando del chat.",
        CLEAR_TIP = "La flecha desaparece sola cuando llegas al sitio.",
        SOUND_TIP = "Suena un aviso corto cuando llegas al sitio.",
        LOCKED_TIP = "Así no mueves la flecha sin querer. Desmárcala para arrastrarla a otro sitio.",
        COPY = "Ctrl+C para copiar, Escape para cerrar",
        BUTTON = "Botón del minimapa",
        CLICK = "Clic: opciones",
        WELCOME = "listo. Escribe /way 50 50 o haz Ctrl+clic en el mapa y sigue la flecha.",
        HOW = "/way 42.5 61.3 nombre\n/way Zona 42.5 61.3\n/way clear, o clic derecho en la flecha, lo quita.\nTambién sirve Ctrl+clic en el mapa.",
        CLEAR = "Quitar el punto al llegar",
        SOUND = "Sonar al llegar",
        LOCKED = "Fijar la flecha en su sitio",
        YARDS = "%d m",
        FAR = "Otro continente",
        SET = "flecha hacia %s (%.1f, %.1f).",
        ARRIVED = "has llegado.",
        BAD = "no lo he entendido. Ejemplo: /way 42.5 61.3",
        NO_ZONE = "no encuentro la zona «%s».",
        NO_PIN = "el juego no permite poner puntos en este mapa.",
    },
    -- Portugués
    {
        DEVELOPED = "Desenvolvido por GG Forge",
        BUTTON_TIP = "O botão ao lado do minimapa que abre esta janela. Sem ele, use o comando do chat.",
        CLEAR_TIP = "A seta some sozinha quando você chega ao lugar.",
        SOUND_TIP = "Toca um aviso curto quando você chega ao lugar.",
        LOCKED_TIP = "Assim você não move a seta sem querer. Desmarque para arrastá-la a outro lugar.",
        COPY = "Ctrl+C para copiar, Escape para fechar",
        BUTTON = "Botão do minimapa",
        CLICK = "Clique: opções",
        WELCOME = "pronto. Digite /way 50 50 ou Ctrl+clique no mapa e siga a seta.",
        HOW = "/way 42.5 61.3 nome\n/way Zona 42.5 61.3\n/way clear, ou clique direito na seta, remove.\nCtrl+clique no mapa também serve.",
        CLEAR = "Remover o ponto ao chegar",
        SOUND = "Tocar um som ao chegar",
        LOCKED = "Travar a seta no lugar",
        YARDS = "%d m",
        FAR = "Outro continente",
        SET = "seta para %s (%.1f, %.1f).",
        ARRIVED = "você chegou.",
        BAD = "não entendi. Exemplo: /way 42.5 61.3",
        NO_ZONE = "não encontro a zona \"%s\".",
        NO_PIN = "o jogo não permite pontos neste mapa.",
    },
}

ns.L = TEXTS[ns.LANG]
