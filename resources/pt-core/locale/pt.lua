local Translations = {
    -- Add your Portuguese translations here
    ['resource_loaded'] = 'Recurso carregado com sucesso!',
    ['error_occurred'] = 'Ocorreu um erro: %s',
    ['success_message'] = 'Operação realizada com sucesso!',
}

Lang = Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
