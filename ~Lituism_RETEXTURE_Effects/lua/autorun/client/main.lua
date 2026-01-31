Logger.Info("НАЧАЛО РАЗРУШЕНИЯ ТЕКСТУР ЭФФЕКТОВ И ДЕКАЛЕЙ...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

GOLU.Addons.RetextureEffects = GOLU.Addons.RetextureEffects or {}

hook.Add("InitPostEntity", "GOLU_Retexture_Effects_Init", function()
	local P = LocalPlayer()
	-- Обновление текстуры фонарика
	P:ConCommand("mat_reloadtexture effects/flashlight001" )
	P:ConCommand("mat_reloadmaterial effects/flashlight001")
	
	-- Увеличение лимита декалей
	P:ConCommand("mp_decals 16384"          )
	P:ConCommand("r_maxmodeldecal 16384"    )
	P:ConCommand("r_decals 16384"           )
	P:ConCommand("r_decal_cover_count 16384")
	P:ConCommand("r_decalstaticprops 1"     )
	P:ConCommand("r_decal_cover_count 50"   )
	P:ConCommand("r_decal_overlap_area 1"   )
	P:ConCommand("r_decal_overlap_count 50" )
end)

list.Set("LampTextures", "golu/light/GOLU"              , {Name = "GOLU"                   })
list.Set("LampTextures", "golu/light/Flashlight"        , {Name = "Фонарик"                })
list.Set("LampTextures", "golu/light/NG"                , {Name = "NG"                     })
list.Set("LampTextures", "golu/light/CrazySun"          , {Name = "Безумное солнце"        })
list.Set("LampTextures", "golu/light/Matrix"            , {Name = "Матрица"                })
list.Set("LampTextures", "golu/light/LeFace"            , {Name = "Чьё-то лицо"            })
list.Set("LampTextures", "golu/light/Grid"              , {Name = "Сетка"                  })
list.Set("LampTextures", "golu/light/GridInverted"      , {Name = "Сетка (инвертированная)"})
list.Set("LampTextures", "golu/light/RGB"               , {Name = "RGB"                    })
list.Set("LampTextures", "golu/light/Emoji"             , {Name = "Эмодзи"                 })
list.Set("LampTextures", "golu/light/DevTest"           , {Name = "DEV TEST"               })
list.Set("LampTextures", "golu/light/Ventilation"       , {Name = "Вентиляция"             })
list.Set("LampTextures", "golu/light/Triangle"          , {Name = "Треугольник"            })
list.Set("LampTextures", "golu/light/PedestrianCrossing", {Name = "Пешеходный переход"     })
list.Set("LampTextures", "golu/light/Ring"              , {Name = "Кольцо"                 })
list.Set("LampTextures", "golu/light/AD"                , {Name = "Реклама"                })
list.Set("LampTextures", "golu/light/Crack"             , {Name = "Трещина"                })
list.Set("LampTextures", "golu/light/GOLU_Text"         , {Name = "Текст \"GOLU\""         })
list.Set("LampTextures", "golu/light/Trollface"         , {Name = "Trollface"              })
list.Set("LampTextures", "golu/light/TestFrame"         , {Name = "Тестовая диаграмма"     })
list.Set("LampTextures", "golu/light/Projector"         , {Name = "Проектор"               })
list.Set("LampTextures", "golu/light/Photo"             , {Name = "Фото"                   })
list.Set("LampTextures", "golu/light/Noise"             , {Name = "Шум"                    })