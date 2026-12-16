"
I am the Verne provider that integrates the Logos book with an agent loop. When a LogosDocumentSaved announcement arrives (via LogosEventsHub) I build the state (document kind, name, previous and new text, known entities index) and run Verne loopOnState: so the LLM steers a sequence of Logos actions; each action mutates the model and flushes the touched entity to disk. Configured with an LLM url and model name (Ollama style by default), forked by default.
"
Class {
	#name : 'VerneLogosProvider',
	#superclass : 'VerneProvider',
	#instVars : [
		'book',
		'verne',
		'asynchronous'
	],
	#category : 'Verne-Logos-Core',
	#package : 'Verne-Logos',
	#tag : 'Core'
}

{ #category : 'integrating' }
VerneLogosProvider class >> installFor: aLogosBook [

	"Create a provider for the book, register it into the default Verne loop and subscribe it to the Logos events hub."

	| provider |
	provider := self onBook: aLogosBook.
	provider verne toolRegistry registerProvider: provider.
	provider subscribeToLogosEvents.
	^ provider

]

{ #category : 'instance creation' }
VerneLogosProvider class >> onBook: aLogosBook [

	^ self new
		book: aLogosBook;
		setupTools;
		yourself

]

{ #category : 'tools' }
VerneLogosProvider >> addMarkdownContentToCharacter: aName text: aText [

	| target |
	target := self characterNamed: aName.
	target
		ifNil: [ ^ 'personaje no encontrado: ' , aName ].
	target markdownContent: ((target markdownContent asString) , String cr , String cr , aText).
	self flush: target.
	^ 'biografia actualizada: ' , aName

]

{ #category : 'tools' }
VerneLogosProvider >> addMarkdownContentToEpisode: aTitle text: aText [

	| target |
	target := self episodeNamed: aTitle.
	target
		ifNil: [ ^ 'episodio no encontrado: ' , aTitle ].
	target markdownContent: ((target markdownContent asString) , String cr , String cr , aText).
	self flush: target.
	^ 'narracion actualizada: ' , aTitle

]

{ #category : 'accessing' }
VerneLogosProvider >> asynchronous [

	^ asynchronous

]

{ #category : 'accessing' }
VerneLogosProvider >> asynchronous: aBoolean [
	asynchronous := aBoolean

]

{ #category : 'accessing' }
VerneLogosProvider >> book [

	^ book

]

{ #category : 'accessing' }
VerneLogosProvider >> book: aLogosBook [
	book := aLogosBook

]

{ #category : 'tools' }
VerneLogosProvider >> characterNamed: aName [

	^ book characters
		detect: [ :eachCharacter | (eachCharacter name asLowercase) = (aName asLowercase) ]
		ifNone: [ nil ]

]

{ #category : 'configuring' }
VerneLogosProvider >> configureVerneWithLlmUrl: aUrlString modelName: aModelNameString [

	self verne setLlmUrl: aUrlString modelName: aModelNameString.
	^ self verne

]

{ #category : 'tools' }
VerneLogosProvider >> createCharacter: aName content: aContent [

	| createdCharacter |
	createdCharacter := LogosCharacter named: aName.
	aContent notEmpty
		ifTrue: [ createdCharacter biography: aContent ].
	book addCharacter: createdCharacter.
	self flush: createdCharacter.
	^ 'personaje creado y guardado: ' , aName

]

{ #category : 'tools' }
VerneLogosProvider >> createEpisode: aTitle content: aContent [

	| createdEpisode |
	createdEpisode := LogosEpisode titled: aTitle.
	aContent notEmpty
		ifTrue: [ createdEpisode narration: aContent ].
	book addEpisode: createdEpisode.
	self flush: createdEpisode.
	^ 'episodio creado y guardado: ' , aTitle

]

{ #category : 'looping' }
VerneLogosProvider >> documentSaved: aLogosDocumentSaved [
	"Entry point subscribed to LogosEventsHub: run the Verne loop over the saved document state."

	| state |
	book ifNil: [ book := aLogosDocumentSaved book ].
	[ state := self stateFor: aLogosDocumentSaved.
	verne maxIterations: 6.
	asynchronous
		ifTrue: [ [ verne loopOnState: state ] fork ]
		ifFalse: [ verne loopOnState: state ] ]
		on: Error
		do: [ :e |
			Transcript show: '[Verne-Logos] error en el bucle: ' , (e printString).
			Transcript cr ]

]

{ #category : 'tools' }
VerneLogosProvider >> episodeNamed: aTitle [

	^ book episodes
		detect: [ :eachEpisode | (eachEpisode title asLowercase) = (aTitle asLowercase) ]
		ifNone: [ nil ]

]

{ #category : 'tools' }
VerneLogosProvider >> flush: anEntity [

	(anEntity respondsTo: #persistUsing:)
		ifTrue: [ anEntity persistUsing: book ].
	^ anEntity

]

{ #category : 'initializing' }
VerneLogosProvider >> initialize [

	super initialize.
	book := nil.
	verne := nil.
	asynchronous := true.
	tools := OrderedCollection new.
	self setUrl: 'logos://book'.
	self setupTools
]

{ #category : 'initializing' }
VerneLogosProvider >> refreshTools [

	tools := OrderedCollection new.
	tools add: (self toolNamed: 'create_character'
		prompting: 'Crea un personaje nuevo. action y target: nombre completo. value: texto opcional que se guarda como su biografia en markdown.'
		actionBlock: [ :eachAction |
			self createCharacter: (eachAction at: #target ifAbsent: [ '' ]) content: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'add_biography_content'
		prompting: 'Agrega un parrafo a la biografia de un personaje ya conocido. action y target: nombre, value: parrafo.'
		actionBlock: [ :eachAction |
			self addMarkdownContentToCharacter: (eachAction at: #target ifAbsent: [ '' ]) text: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'create_episode'
		prompting: 'Crea un episodio nuevo. action y target: titulo, value: narracion inicial.'
		actionBlock: [ :eachAction |
			self createEpisode: (eachAction at: #target ifAbsent: [ '' ]) content: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'add_narration_content'
		prompting: 'Agrega un parrafo a la narracion de un episodio ya conocido. action y target: titulo, value: parrafo.'
		actionBlock: [ :eachAction |
			self addMarkdownContentToEpisode: (eachAction at: #target ifAbsent: [ '' ]) text: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'update_character_field'
		prompting: 'Actualiza un campo de un personaje conocido. action y target: nombre, value: campo=valor, campos posibles: birthDate, birthPlace, deathDate, deathPlace; styles: valores separados por coma.'
		actionBlock: [ :eachAction |
			self updateCharacterField: (eachAction at: #target ifAbsent: [ '' ]) assignment: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'update_episode_field'
		prompting: 'Actualiza un campo de un episodio conocido. action y target: titulo, value: campo=valor, campos posibles: date, place, context, impact.'
		actionBlock: [ :eachAction |
			self updateEpisodeField: (eachAction at: #target ifAbsent: [ '' ]) assignment: (eachAction at: #value ifAbsent: [ '' ]) ]).
	tools add: (self toolNamed: 'nothing_relevant'
		prompting: 'El texto no revela informacion nueva de personajes ni episodios. value: vacio.'
		actionBlock: [ :eachAction | 'sin cambios' ])

]

{ #category : 'initializing' }
VerneLogosProvider >> setupTools [

	self refreshTools
]

{ #category : 'looping' }
VerneLogosProvider >> stateFor: aLogosDocumentSaved [
	"Build the state dictionary handed to the Verne loop for the saved document."

	| theEntity kind |
	theEntity := aLogosDocumentSaved entity.
	(theEntity respondsTo: #name)
		ifTrue: [ kind := 'personaje' ]
		ifFalse: [ kind := 'episodio' ].
	^ Dictionary new
		at: #kind put: kind;
		at: #name put: ((theEntity respondsTo: #name)
			ifTrue: [ theEntity name ]
			ifFalse: [ theEntity title ]);
		at: #previousText put: (aLogosDocumentSaved oldContent asString);
		at: #newText put: (aLogosDocumentSaved newContent asString);
		at: #knownCharacters put: (book characters collect: [ :eachCharacter | eachCharacter name ] as: Array);
		at: #knownEpisodes put: (book episodes collect: [ :eachEpisode | eachEpisode title ] as: Array);
		yourself

]

{ #category : 'subscribing' }
VerneLogosProvider >> subscribeToLogosEvents [

	LogosEventsHub current
		when: LogosDocumentSaved
		send: #documentSaved:
		to: self

]

{ #category : 'initializing' }
VerneLogosProvider >> toolNamed: aString prompting: aPromptingString actionBlock: aBlock [

	^ VerneLogosTool new
		name: aString;
		prompting: aPromptingString;
		actionBlock: aBlock;
		yourself

]

{ #category : 'subscribing' }
VerneLogosProvider >> unsubscribeFromLogosEvents [

	LogosEventsHub current unsubscribe: self

]

{ #category : 'tools' }
VerneLogosProvider >> updateCharacterField: aName assignment: anAssignment [

	| target fieldName fieldValue |
	target := self characterNamed: aName.
	target
		ifNil: [ ^ 'personaje no encontrado: ' , aName ].
	fieldName := (anAssignment copyUpTo: $=) asLowercase trimBoth.
	fieldValue := (anAssignment copyAfter: $=) trimBoth.
	fieldName = 'birthdate'
		ifTrue: [ target birthDate: fieldValue ].
	fieldName = 'birthplace'
		ifTrue: [ target birthPlace: fieldValue ].
	fieldName = 'deathdate'
		ifTrue: [ target deathDate: fieldValue ].
	fieldName = 'deathplace'
		ifTrue: [ target deathPlace: fieldValue ].
	fieldName = 'styles'
		ifTrue: [ (fieldValue splitOn: ',') do: [ :eachStyle |
			target addStyle: (eachStyle trimBoth) ] ].
	self flush: target.
	^ 'personaje actualizado: ' , aName , ' / ' , fieldName

]

{ #category : 'tools' }
VerneLogosProvider >> updateEpisodeField: aTitle assignment: anAssignment [

	| target fieldName fieldValue |
	target := self episodeNamed: aTitle.
	target
		ifNil: [ ^ 'episodio no encontrado: ' , aTitle ].
	fieldName := (anAssignment copyUpTo: $=) asLowercase trimBoth.
	fieldValue := (anAssignment copyAfter: $=) trimBoth.
	fieldName = 'date'
		ifTrue: [ target date: fieldValue ].
	fieldName = 'place'
		ifTrue: [ target place: fieldValue ].
	fieldName = 'context'
		ifTrue: [ target context: fieldValue ].
	fieldName = 'impact'
		ifTrue: [ target impact: fieldValue ].
	self flush: target.
	^ 'episodio actualizado: ' , aTitle , ' / ' , fieldName

]

{ #category : 'accessing' }
VerneLogosProvider >> verne [

	^ verne ifNil: [ verne := Verne default ]

]

{ #category : 'accessing' }
VerneLogosProvider >> verne: aVerneInstance [
	verne := aVerneInstance

]
