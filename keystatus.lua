local keystatus = {
  broken = {},
  brokentext = {},
  repaired = {},
  repairedtext = {},

  repair = function(ks,key,text)
    ks.repaired[key] = true
    if text then ks.repairedtext[text] = true end
  end,

  destroy = function(ks,key,text)
    ks.broken[key] = true
    if text then ks.brokentext[text] = true end
  end
}
return keystatus
