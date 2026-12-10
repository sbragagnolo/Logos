"
I am the editable sheet panel of the Logos browser: I load the character or episode announced from the cast index, show and let the reviewer edit its values (scalar fields plus editable styles and participants lists, known masters read-only), and persist through the book store on the panel save request.
"
Class {
	#name : 'LogosSheetView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'notebookPresenter',
		'characterPage',
		'episodePage',
		'book',
		'character',
		'episode',
		'characterNameField',
		'characterBirthDateField',
		'characterBirthPlaceField',
		'characterDeathDateField',
		'characterDeathPlaceField',
		'characterStylesList',
		'characterStylesInput',
		'characterMastersList',
		'episodeTitleField',
		'episodeDateField',
		'episodePlaceField',
		'episodeContextField',
		'episodeImpactField',
		'episodeParticipantsList',
		'episodeParticipantsDropList'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'actions' }
LogosSheetView >> addCharacterStyle [

	character ifNil: [ ^ self ].
	characterStylesInput text notEmpty
		ifFalse: [ ^ self ].
	character addStyle: characterStylesInput text.
	characterStylesInput text: ''.
	self refreshCharacterStyles

]

{ #category : 'actions' }
LogosSheetView >> addEpisodeParticipant [

	| selectedParticipantCharacter |
	episode ifNil: [ ^ self ].
	selectedParticipantCharacter := episodeParticipantsDropList selectedItem.
	selectedParticipantCharacter
		ifNil: [ ^ self ].
	episode addParticipant: selectedParticipantCharacter.
	self refreshEpisodeParticipants

]

{ #category : 'actions' }
LogosSheetView >> applyCharacterFields [

	character name: characterNameField text.
	character birthDate: characterBirthDateField text.
	character birthPlace: characterBirthPlaceField text.
	character deathDate: characterDeathDateField text.
	character deathPlace: characterDeathPlaceField text

]

{ #category : 'actions' }
LogosSheetView >> applyEpisodeFields [

	episode title: episodeTitleField text.
	episode date: episodeDateField text.
	episode place: episodePlaceField text.
	episode context: episodeContextField text.
	episode impact: episodeImpactField text

]

{ #category : 'accessing' }
LogosSheetView >> book [

	^ book

]

{ #category : 'accessing' }
LogosSheetView >> character [

	^ character

]

{ #category : 'accessing' }
LogosSheetView >> characterBirthDateField [

	^ characterBirthDateField

]

{ #category : 'accessing' }
LogosSheetView >> characterBirthPlaceField [

	^ characterBirthPlaceField

]

{ #category : 'accessing' }
LogosSheetView >> characterDeathDateField [

	^ characterDeathDateField

]

{ #category : 'accessing' }
LogosSheetView >> characterDeathPlaceField [

	^ characterDeathPlaceField

]

{ #category : 'private' }
LogosSheetView >> characterFieldsGrid [

	^ SpGridLayout new
		columnHomogeneous: false;
		column: 2 expand: true;
		add: 'Nombre' atPoint: 1 @ 1;
		add: characterNameField atPoint: 2 @ 1;
		add: 'Fecha de nacimiento' atPoint: 1 @ 2;
		add: characterBirthDateField atPoint: 2 @ 2;
		add: 'Lugar de nacimiento' atPoint: 1 @ 3;
		add: characterBirthPlaceField atPoint: 2 @ 3;
		add: 'Fecha de muerte' atPoint: 1 @ 4;
		add: characterDeathDateField atPoint: 2 @ 4;
		add: 'Lugar de muerte' atPoint: 1 @ 5;
		add: characterDeathPlaceField atPoint: 2 @ 5;
		yourself

]

{ #category : 'accessing' }
LogosSheetView >> characterMastersList [

	^ characterMastersList

]

{ #category : 'accessing' }
LogosSheetView >> characterNameField [

	^ characterNameField

]

{ #category : 'private' }
LogosSheetView >> characterPageLayout [

	| stylesRow |
	stylesRow := SpBoxLayout newLeftToRight
		add: characterStylesInput;
		add: (self newButtonLabeled: 'Agregar estilo' action: [ self addCharacterStyle ]);
		add: (self newButtonLabeled: 'Quitar estilo' action: [ self removeSelectedCharacterStyle ]);
		yourself.
	^ SpBoxLayout newTopToBottom
		add: self characterFieldsGrid;
		add: stylesRow;
		add: characterStylesList expand: true;
		add: (self newLabelWithText: 'Maestros conocidos');
		add: characterMastersList expand: true;
		yourself

]

{ #category : 'accessing' }
LogosSheetView >> characterStylesInput [

	^ characterStylesInput

]

{ #category : 'accessing' }
LogosSheetView >> characterStylesList [

	^ characterStylesList

]

{ #category : 'accessing' }
LogosSheetView >> episode [

	^ episode

]

{ #category : 'accessing' }
LogosSheetView >> episodeContextField [

	^ episodeContextField

]

{ #category : 'accessing' }
LogosSheetView >> episodeDateField [

	^ episodeDateField

]

{ #category : 'private' }
LogosSheetView >> episodeFieldsGrid [

	^ SpGridLayout new
		columnHomogeneous: false;
		column: 2 expand: true;
		add: 'Título' atPoint: 1 @ 1;
		add: episodeTitleField atPoint: 2 @ 1;
		add: 'Fecha' atPoint: 1 @ 2;
		add: episodeDateField atPoint: 2 @ 2;
		add: 'Lugar' atPoint: 1 @ 3;
		add: episodePlaceField atPoint: 2 @ 3;
		add: 'Contexto' atPoint: 1 @ 4;
		add: episodeContextField atPoint: 2 @ 4;
		add: 'Impacto' atPoint: 1 @ 5;
		add: episodeImpactField atPoint: 2 @ 5;
		yourself

]

{ #category : 'accessing' }
LogosSheetView >> episodeImpactField [

	^ episodeImpactField

]

{ #category : 'private' }
LogosSheetView >> episodePageLayout [

	| participantsRow |
	participantsRow := SpBoxLayout newLeftToRight
		add: episodeParticipantsDropList;
		add: (self newButtonLabeled: 'Agregar participante' action: [ self addEpisodeParticipant ]);
		add: (self newButtonLabeled: 'Quitar participante' action: [ self removeSelectedEpisodeParticipant ]);
		yourself.
	^ SpBoxLayout newTopToBottom
		add: self episodeFieldsGrid;
		add: participantsRow;
		add: episodeParticipantsList expand: true;
		yourself

]

{ #category : 'accessing' }
LogosSheetView >> episodeParticipantsDropList [

	^ episodeParticipantsDropList

]

{ #category : 'accessing' }
LogosSheetView >> episodeParticipantsList [

	^ episodeParticipantsList

]

{ #category : 'accessing' }
LogosSheetView >> episodePlaceField [

	^ episodePlaceField

]

{ #category : 'accessing' }
LogosSheetView >> episodeTitleField [

	^ episodeTitleField

]

{ #category : 'events' }
LogosSheetView >> eventCharacterSelected: anAnnouncement [

	book := anAnnouncement book.
	character := anAnnouncement character.
	episode := nil.
	characterNameField text: character name.
	characterBirthDateField text: character birthDate.
	characterBirthPlaceField text: character birthPlace.
	characterDeathDateField text: character deathDate.
	characterDeathPlaceField text: character deathPlace.
	self refreshCharacterStyles.
	self refreshCharacterMasters.
	self refreshEpisodeParticipantsDropList.
	notebookPresenter selectPageIndex: 1

]

{ #category : 'events' }
LogosSheetView >> eventEpisodeSelected: anAnnouncement [

	book := anAnnouncement book.
	episode := anAnnouncement episode.
	character := nil.
	episodeTitleField text: episode title.
	episodeDateField text: episode date.
	episodePlaceField text: episode place.
	episodeContextField text: episode context.
	episodeImpactField text: episode impact.
	self refreshEpisodeParticipants.
	self refreshEpisodeParticipantsDropList.
	notebookPresenter selectPageIndex: 2

]

{ #category : 'initialization' }
LogosSheetView >> initializePanelWidget: aPanelWidgetPresenter [

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: self saveSheet ]

]

{ #category : 'initialization' }
LogosSheetView >> initializePresenters [

	super initializePresenters.
	self instantiateFields.
	self instantiateLists.
	characterPage := self instantiate: SpPresenter.
	characterPage layout: self characterPageLayout.
	episodePage := self instantiate: SpPresenter.
	episodePage layout: self episodePageLayout.
	notebookPresenter := self instantiate: SpNotebookPresenter.
	notebookPresenter
		addPage: (SpNotebookPage title: 'Personaje' provider: [ characterPage ]);
		addPage: (SpNotebookPage title: 'Episodio' provider: [ episodePage ]).
	self layout: (SpBoxLayout newTopToBottom
		add: notebookPresenter expand: true;
		yourself)

]

{ #category : 'initialization' }
LogosSheetView >> instantiateFields [

	characterNameField := self instantiate: SpTextPresenter.
	characterBirthDateField := self instantiate: SpTextPresenter.
	characterBirthPlaceField := self instantiate: SpTextPresenter.
	characterDeathDateField := self instantiate: SpTextPresenter.
	characterDeathPlaceField := self instantiate: SpTextPresenter.
	episodeTitleField := self instantiate: SpTextPresenter.
	episodeDateField := self instantiate: SpTextPresenter.
	episodePlaceField := self instantiate: SpTextPresenter.
	episodeContextField := self instantiate: SpTextPresenter.
	episodeImpactField := self instantiate: SpTextPresenter

]

{ #category : 'initialization' }
LogosSheetView >> instantiateLists [

	characterStylesList := self instantiate: SpListPresenter.
	characterStylesList display: [ :eachStyle | eachStyle asString ].
	characterStylesInput := self instantiate: SpTextPresenter.
	characterMastersList := self instantiate: SpListPresenter.
	characterMastersList display: [ :eachMaster | eachMaster name ].
	episodeParticipantsList := self instantiate: SpListPresenter.
	episodeParticipantsList display: [ :eachParticipant | eachParticipant name ].
	episodeParticipantsDropList := self instantiate: SpDropListPresenter.
	episodeParticipantsDropList display: [ :eachParticipant | eachParticipant name ]

]

{ #category : 'private' }
LogosSheetView >> newButtonLabeled: aString action: aBlock [

	^ (self instantiate: SpButtonPresenter)
		label: aString;
		action: aBlock;
		yourself

]

{ #category : 'private' }
LogosSheetView >> newLabelWithText: aString [

	^ (self instantiate: SpLabelPresenter) label: aString

]

{ #category : 'accessing' }
LogosSheetView >> notebookPresenter [

	^ notebookPresenter

]

{ #category : 'private' }
LogosSheetView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle

]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterMasters [

	characterMastersList items: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character knownMasters asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterStyles [

	characterStylesList items: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character styles asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipants [

	episodeParticipantsList items: (episode
		ifNil: [ #(  ) ]
		ifNotNil: [ episode participants asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipantsDropList [

	episodeParticipantsDropList items: (book
		ifNil: [ #(  ) ]
		ifNotNil: [ book characters ])

]

{ #category : 'private' }
LogosSheetView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Ficha' ]

]

{ #category : 'events' }
LogosSheetView >> registerToEvents [

	super registerToEvents.
	self announcer when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self announcer when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self.
	self notificationCenter when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self notificationCenter when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedCharacterStyle [

	| selectedStyle |
	character ifNil: [ ^ self ].
	selectedStyle := characterStylesList selectedItem.
	selectedStyle
		ifNil: [ ^ self ].
	character styles remove: selectedStyle.
	self refreshCharacterStyles

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedEpisodeParticipant [

	| selectedParticipant |
	episode ifNil: [ ^ self ].
	selectedParticipant := episodeParticipantsList selectedItem.
	selectedParticipant
		ifNil: [ ^ self ].
	episode participants remove: selectedParticipant.
	self refreshEpisodeParticipants

]

{ #category : 'actions' }
LogosSheetView >> saveSheet [
	"Apply the edited fields to the loaded entity and persist it through its book; answer whether something was applied."

	character
		ifNotNil: [
			self applyCharacterFields.
			(book notNil and: [ book rootFolder notNil ])
				ifTrue: [ character saveOn: book ].
			^ true ].
	episode
		ifNotNil: [
			self applyEpisodeFields.
			(book notNil and: [ book rootFolder notNil ])
				ifTrue: [ episode saveOn: book ].
			^ true ].
	^ false

]
