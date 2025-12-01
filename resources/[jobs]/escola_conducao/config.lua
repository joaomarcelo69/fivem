DrivingSchoolConfig = {
    npc = {
        model = 's_m_y_busboy_01',
        spawn = { x = -826.45, y = -1335.32, z = 5.1, heading = 60.0 },
        interaction = { x = -825.98, y = -1334.37, z = 5.1 },
        interactionRange = 2.0,
        prompt = 'Pressione ~INPUT_CONTEXT~ para iniciar a aula prática com o instrutor virtual.'
    },
    lessonVehicle = {
        model = 'blista',
        spawn = { x = -831.68, y = -1330.89, z = 5.15, heading = 84.0 },
        platePrefix = 'IMT '
    },
    practiceRoute = {
        {
            coords = { x = -828.74, y = -1341.74, z = 5.0 },
            instruction = 'Siga em frente e saia do parque de estacionamento da escola de condução.'
        },
        {
            coords = { x = -815.16, y = -1287.73, z = 5.0 },
            instruction = 'Vire à direita no cruzamento e mantenha a faixa da direita.'
        },
        {
            coords = { x = -744.92, y = -1299.64, z = 4.9 },
            instruction = 'Pare antes do stop, verifique ambos os lados e avance quando estiver seguro.'
        },
        {
            coords = { x = -722.83, y = -1403.24, z = 5.0 },
            instruction = 'Faça a rotunda com sinalização adequada e regresse em direção à escola.'
        },
        {
            coords = { x = -801.34, y = -1416.41, z = 5.0 },
            instruction = 'Estacione na zona delimitada e finalize a aula prática.'
        }
    },
    stageRadius = 12.0,
    waypointSprite = 1,
    waypointColour = 46
}
