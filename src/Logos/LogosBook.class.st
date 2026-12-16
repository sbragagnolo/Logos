"
I am the root of the Logos book model: a book has a title and holds its parts, characters, episodes and resources. I answer the parts in treeChildren so the tree view of the book browser can display me. I also provide the Wutan seed through newWutan.
"
Class {
	#name : 'LogosBook',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'parts',
		'characters',
		'episodes',
		'resources',
		'rootFolder'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosBook class >> loadFrom: aRootFolder [
	"Answer a new LogosBook rebuilt from the folder tree below aRootFolder."

	^ LogosStore readBookFrom: aRootFolder

]

{ #category : 'instance creation' }
LogosBook class >> newWutan [
	"Answer the seed book for the Wutan history project, preloaded with the lineage part, its two chapters, the Li Shuwen and Liu Yunqiao character sheets and the founding episode."

	| book episode liShuwen liuYunqiao part |
	book := self titled: 'Wutan, la escuela de kungfu taiwanesa'.
	part := LogosPart new title: 'Primera parte: orígenes y linaje'.
	part addChapter: (LogosChapter new title: 'La fundación de Wutan').
	part addChapter: (LogosChapter new title: 'Li Shuwen, el lanza divina').
	book addPart: part.
	liShuwen := LogosCharacter named: 'Li Shuwen'.
	liShuwen
		birthDate: '1862';
		birthPlace: 'Cangzhou';
		deathDate: '1934';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan'.
	liuYunqiao := LogosCharacter named: 'Liu Yunqiao'.
	liuYunqiao
		birthDate: '1909';
		birthPlace: 'Cangzhou';
		deathDate: '1992';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan'.
	liuYunqiao knowsMaster: liShuwen.
	book addCharacter: liShuwen.
	book addCharacter: liuYunqiao.
	episode := LogosEpisode titled: 'Fundación de Wutan'.
	episode
		date: '1969';
		place: 'Taichung, Taiwán';
		addParticipant: liuYunqiao.
	book addEpisode: episode.
	^ book
]

{ #category : 'instance creation' }
LogosBook class >> newWutanFull [
	"Answer the complete Wutan project book: the seed of newWutan enriched with the full lineage of characters, their biographies and styles, and all the story episodes of the school."

	^ self newWutan completeWutanContent
]

{ #category : 'adding' }
LogosBook >> addCharacter: aLogosCharacter [

	characters add: aLogosCharacter
]

{ #category : 'adding' }
LogosBook >> addEpisode: aLogosEpisode [

	episodes add: aLogosEpisode
]

{ #category : 'adding' }
LogosBook >> addPart: aLogosPart [

	parts add: aLogosPart
]

{ #category : 'adding' }
LogosBook >> addResource: aLogosResource [

	resources add: aLogosResource
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodes [
	"Add every story episode of the Wutan project, in mainland China and in Taiwan, after the seed founding episode."

	self addWutanEpisodesInChina.
	self addWutanEpisodesInTaiwan
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodesInChina [
	"Add the episodes of the Wutan story that happen in mainland China."

	| liShuwen liuYunqiao huoDiange |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	huoDiange := self characterNamed: 'Huo Diange' ifAbsent: [ ^ self ].
	self addEpisode: ((LogosEpisode titled: 'El entrenamiento en la hacienda Liu')
			 narration:
				 'La familia Liu mantenía en su hacienda de Cangzhou una afición práctica por las artes marciales, e invitó a Li Shuwen a instruirla: ahí comenzó el joven Liu Yunqiao su formación. El régimen fue severo, casi monástico: posturas mantenidas durante períodos largos, la fuerza corta del baji, la lanza desde el primer día y repetición hasta la precisión. Esa convivencia forjó la confianza que sostuvo toda la transmisión posterior.';
			 place: 'Cangzhou, Hebei';
			 context: 'La década de 1920';
			 addParticipant: liShuwen;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'La inclusión en el ejército')
			 narration:
				 'Formado en el combate cercano, Liu Yunqiao ingresó al ejército nacionalista y se desempeñó como instructor de las guardias de élite del liderazgo. La escuela de Cangzhou sirvió a la pedagogía militar: lanza, baji y trabajo en pares para formar cuadros de combate.';
			 context: 'Década de 1930';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'La época de la revolución')
			 narration:
				 'Los años de Liu Yunqiao en el ejército coincidieron con el fin de la era de los caudillos del norte, la invasión japonesa y la guerra civil. El Bajiquan viajó dentro de los cuadros militares: la derrota nacionalista de 1949 cerró esa etapa en el continente y abrió la del exilio en Taiwán.';
			 date: '1949';
			 place: 'China continental';
			 impact: 'La retirada nacionalista llevó la línea de Cangzhou a Taiwán';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Los otros estudiantes de Li Shuwen')
			 narration:
				 'La enseñanza de Li Shuwen no terminó en la familia Liu: entre sus discípulos se contó Huo Diange, instructor de la guardia del último emperador Puyi, y otros practicantes de Cangzhou y Tianjin. Esa generación probó la fuerza corta del baji en duelos y en puestos de instructor, y sostuvo la línea de la lanza divina en el norte.';
			 addParticipant: liShuwen;
			 addParticipant: huoDiange;
			 yourself)
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodesInTaiwan [
	"Add the episodes of the Wutan story that happen in Taiwan and abroad."

	| liuYunqiao xuJi linZhongxi suYuchang |
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	xuJi := self characterNamed: 'Xu Ji' ifAbsent: [ ^ self ].
	linZhongxi := self characterNamed: 'Lin Zhongxi' ifAbsent: [ ^ self ].
	suYuchang := self characterNamed: 'Su Yuchang' ifAbsent: [ ^ self ].
	self addEpisode: ((LogosEpisode titled: 'La llegada a Taiwán')
			 narration:
				 'Con la retirada nacionalista, Liu Yunqiao llegó a Taiwán junto al ejército. El Bajiquan, casi desconocido en la isla hasta entonces, llegó con él: primero el taller fue el medio militar, mientras la tradición aguardaba su apertura al público civil.';
			 date: '1949';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Las generaciones de Wutan')
			 narration:
				 'El Wutan organizó a sus alumnos en generaciones de estudio. La primera camada (Xu Ji, Lin Zhongxi y Su Yuchang) formó el núcleo de instructores; cada camada continuó el linaje con docentes propios, y la revista documentó ese relevo con biografías y artículos de cada generación.';
			 addParticipant: liuYunqiao;
			 addParticipant: xuJi;
			 addParticipant: linZhongxi;
			 addParticipant: suYuchang;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'La revista Wutan')
			 narration:
				 'Para documentar la enseñanza y custodiar el linaje, la escuela promovió la revista Wutan: números de artículos técnicos, biografías de los alumnos y relatos de la tradición de Cangzhou. La revista se convirtió en una referencia de las artes marciales chinas en Taiwán y en el registro escrito del proyecto.';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Wutan como escuela')
			 narration:
				 'El centro se consolidó como escuela civil: un plan de estudios organizado por niveles de Bajiquan, con el Piquaquan como complemento, el Baguazhang de caminata circular para el desplazamiento y el trabajo de lanza, sable y bastón. Los instructores formados por Liu Yunqiao enseñaron en el local y luego fundaron sedes propias.';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'El fallecimiento de Liu Yunqiao')
			 narration:
				 'En 1992 falleció Liu Yunqiao en Taiwán. La comunidad del Wutan continuó su obra: la escuela, la revista y las generaciones de alumnos mantuvieron la práctica y extendieron la enseñanza fuera de Taiwán.';
			 date: '1992';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'El viaje de Xu Ji a Estados Unidos')
			 narration:
				 'Xu Ji emigró a Estados Unidos llevando consigo el programa completo de la línea de Liu Yunqiao. El viaje lo volvió uno de los primeros portadores del Bajiquan de Wutan ante el público occidental, con su enseñanza primero en el círculo chino y luego abierta a estudiantes de todo origen.';
			 impact: 'El Bajiquan de la línea de Wutan llegó al público occidental';
			 addParticipant: xuJi;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'La escuela de Xu Ji')
			 narration:
				 'Establecida su escuela en Estados Unidos, Xu Ji enseñó el plan íntegro de Wutan con una propuesta pedagógica propia: el practicar como eje del aprendizaje, la corrección minuciosa de la postura y una lectura crítica de la transmisión por sola demostración. De ahí salieron instructores occidentales del Bajiquan y buena parte de su obra escrita.';
			 addParticipant: xuJi;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Los estilos que se practican en Wutan') narration:
			 'El plan de Wutan comprende tres estilos centrales y el trabajo de armas. El Bajiquan, de la distancia corta y la fuerza explosiva: codos, hombros y golpes de choque de la tradición de Mengcun y Cangzhou. El Piquaquan, de larga distancia y brazos sueltos: latigazos que completan la potencia del baji. El Baguazhang, de la caminata circular: desplazamientos que giran alrededor del oponente y cambios de dirección. En la línea de Cangzhou, Bajiquan y Piquaquan se enseñan como un mismo sistema de fuerzas opuestas y complementarias, y el Baguazhang suma el arte del desplazamiento. La lanza, el sable y el bastón completan el estudio.')
]

{ #category : 'adding' }
LogosBook >> addWutanLineageCharacters [
	"Add the lineage characters around the seed couple: the other student of Li Shuwen and the students of Liu Yunqiao at Wutan."

	| liShuwen liuYunqiao huoDiange xuJi linZhongxi suYuchang |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	huoDiange := LogosCharacter named: 'Huo Diange'.
	huoDiange
		biography:
			'# Huo Diange

Discípulo de Li Shuwen en Cangzhou, formado en el Bajiquan y el trabajo con lanza. Actuó como instructor de la guardia personal del último emperador Puyi: de ese modo la tradición de Cangzhou llegó al corazón del poder imperial. Su línea de enseñanza llevó el baji de la casa al norte de China.';
		addStyle: 'Bajiquan';
		addStyle: 'Lanza (Qiang)';
		knowsMaster: liShuwen.
	xuJi := LogosCharacter named: 'Xu Ji'.
	xuJi
		biography:
			'# Xu Ji

Discípulo de Liu Yunqiao en Taiwán, formado en el programa completo de Wutan: Bajiquan, Piquaquan y Baguazhang. Emigró a Estados Unidos, donde estableció su propia escuela y se volvió uno de los difusores del Bajiquan en Occidente. Escribió artículos y ensayos sobre pedagogía marcial, insistiendo en el practicar como eje del aprendizaje y en una lectura profunda de la tradición de Cangzhou.';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan';
		addStyle: 'Baguazhang';
		knowsMaster: liuYunqiao.
	linZhongxi := LogosCharacter named: 'Lin Zhongxi'.
	linZhongxi
		biography:
			'# Lin Zhongxi

Discípulo de Liu Yunqiao en las camadas tempranas del Wutan. Formado en el Bajiquan y el Piquaquan, enseñó en la escuela y sostuvo la práctica junto a sus compañeros de generación.';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan';
		knowsMaster: liuYunqiao.
	suYuchang := LogosCharacter named: 'Su Yuchang'.
	suYuchang
		biography:
			'# Su Yuchang

Discípulo de Liu Yunqiao, formado en Bajiquan, Piquaquan y Baguazhang. Difundió la enseñanza de la línea fuera de Taiwán, con docencia en varios países de Occidente.';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan';
		addStyle: 'Baguazhang';
		knowsMaster: liuYunqiao.
	self addCharacter: huoDiange.
	self addCharacter: xuJi.
	self addCharacter: linZhongxi.
	self addCharacter: suYuchang
]

{ #category : 'accessing' }
LogosBook >> characterNamed: aString ifAbsent: absentBlock [
	"Answer the character of the book carrying aString as name, or the answer of absentBlock when nobody carries that name."

	^ self characters detect: [ :each | each name = aString ] ifNone: absentBlock
]

{ #category : 'accessing' }
LogosBook >> characters [

	^ characters
]

{ #category : 'adding' }
LogosBook >> completeWutanContent [
	"Enrich a freshly built Wutan book with the full story content: seed character biographies and styles, the lineage characters and all the episodes; answer the book itself."

	self enrichWutanSeedCharacters.
	self addWutanLineageCharacters.
	self addWutanEpisodes.
	^ self
]

{ #category : 'adding' }
LogosBook >> enrichWutanSeedCharacters [
	"Complete the seed characters with their biographies, the missing styles and the narration of the founding episode."

	| liShuwen liuYunqiao wutanFounding |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	liShuwen biography:
		'# Li Shuwen

Maestro de Bajiquan y Piquaquan nacido en Cangzhou, provincia de Hebei. Su maestría con la lanza le valió el apodo de Lanza Divina, y su fama de invencible en duelos recorrió Cangzhou y Tianjin. Su enseñanza fue dura: posturas mantenidas, la fuerza corta del baji y la lanza antes que el brazo largo del pigua. Entrenó, entre otros, a Huo Diange, instructor de la guardia del último emperador, y al joven Liu Yunqiao. Falleció en 1934.'.
	liShuwen addStyle: 'Lanza (Qiang)'.
	liuYunqiao biography:
		'# Liu Yunqiao

Nacido en 1909 en una familia acaudalada de Cangzhou, provincia de Hebei. Se formó desde su juventud en la hacienda familiar bajo Li Shuwen: Bajiquan, Piquaquan y trabajo de armas. En la década de 1930 sirvió como instructor de las guardias de élite del ejército nacionalista. Tras la retirada de 1949 llegó a Taiwán, donde enseñó primero en el ámbito militar y luego en el civil. Fundó el centro Wutan para difundir el Bajiquan, el Piquaquan y el Baguazhang, promovió la revista Wutan y formó a las generaciones que sostienen la tradición hasta hoy. Falleció en 1992.'.
	liuYunqiao addStyle: 'Baguazhang'.
	wutanFounding := self episodeTitled: 'Fundación de Wutan' ifAbsent: [ nil ].
	wutanFounding ifNil: [ ^ self ].
	wutanFounding narration:
		'En 1969 se fundó el Wutan en Taichung: la apertura de la enseñanza al público civil de Taiwán. El centro puso bajo un mismo proyecto el Bajiquan, el Piquaquan y el Baguazhang de la línea de Liu Yunqiao, y dio inicio a la escuela y a la revista que documentarían la tradición.'
]

{ #category : 'accessing' }
LogosBook >> episodeTitled: aString ifAbsent: absentBlock [
	"Answer the episode of the book titled aString, or the answer of absentBlock when no episode carries that title."

	^ self episodes detect: [ :each | each title = aString ] ifNone: absentBlock
]

{ #category : 'accessing' }
LogosBook >> episodes [

	^ episodes
]

{ #category : 'initialization' }
LogosBook >> initialize [

	super initialize.
	title := 'Sin título'.
	parts := OrderedCollection new.
	characters := OrderedCollection new.
	episodes := OrderedCollection new.
	resources := OrderedCollection new
]

{ #category : 'accessing' }
LogosBook >> parts [

	^ parts
]

{ #category : 'accessing' }
LogosBook >> resources [

	^ resources
]

{ #category : 'accessing' }
LogosBook >> rootFolder [
	"Answer the folder the book was saved to or loaded from, or nil when the book is not persisted yet."

	^ rootFolder

]

{ #category : 'accessing' }
LogosBook >> rootFolder: aFileReference [
	rootFolder := aFileReference

]

{ #category : 'saving' }
LogosBook >> saveChapter: aLogosChapter [
	"Persist one chapter (and its part tree) when the book has a root folder; do nothing otherwise so in-memory books stay usable."

	rootFolder isNil
		ifTrue: [ ^ self ].
	(LogosStore on: self) saveChapter: aLogosChapter

]

{ #category : 'saving' }
LogosBook >> saveCharacter: aLogosCharacter [
	"Persist one character (and update its folder) when the book has a root folder; do nothing otherwise so in-memory books stay usable."

	rootFolder isNil
		ifTrue: [ ^ self ].
	(LogosStore on: self) saveCharacter: aLogosCharacter

]

{ #category : 'saving' }
LogosBook >> saveEpisode: aLogosEpisode [
	"Persist one episode (and update its folder) when the book has a root folder; do nothing otherwise so in-memory books stay usable."

	rootFolder isNil
		ifTrue: [ ^ self ].
	(LogosStore on: self) saveEpisode: aLogosEpisode

]

{ #category : 'saving' }
LogosBook >> saveTo: aFileReference [
	"Write the complete book tree below aFileReference and remember it as my root folder."

	rootFolder := aFileReference.
	(LogosStore on: self) saveBook

]

{ #category : 'tree' }
LogosBook >> treeChildren [

	^ parts
]
