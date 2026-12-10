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
		'selectedStyle',
		'selectedParticipant',
		'participantCandidate',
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
		'participantPickList',
		'characterBiographyField',
		'episodeNarrationField'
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

	participantCandidate ifNil: [ ^ self ].
	episode ifNil: [ ^ self ].
	episode addParticipant: participantCandidate.
	self refreshEpisodeParticipants

]

{ #category : 'actions' }
LogosSheetView >> applyCharacterFields [

	character name: characterNameField text.
	character birthDate: characterBirthDateField text.
	character birthPlace: characterBirthPlaceField text.
	character deathDate: characterDeathDateField text.
	character deathPlace: characterDeathPlaceField text.
	character biography: characterBiographyField text

]

{ #category : 'actions' }
LogosSheetView >> applyEpisodeFields [

	episode title: episodeTitleField text.
	episode date: episodeDateField text.
	episode place: episodePlaceField text.
	episode context: episodeContextField text.
	episode impact: episodeImpactField text.
	episode narration: episodeNarrationField text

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
LogosSheetView >> characterBiographyField [

	^ characterBiographyField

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
		add: (self newLabelWithText: 'Biografía (markdown)');
		add: characterBiographyField expand: true;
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

{ #category : 'accessing' }
LogosSheetView >> episodeNarrationField [

	^ episodeNarrationField

]

{ #category : 'private' }
LogosSheetView >> episodePageLayout [

	| participantsRow |
	participantsRow := SpBoxLayout newLeftToRight
		add: (self newButtonLabeled: 'Agregar participante' action: [ self addEpisodeParticipant ]);
		add: (self newButtonLabeled: 'Quitar participante' action: [ self removeSelectedEpisodeParticipant ]);
		yourself.
	^ SpBoxLayout newTopToBottom
		add: self episodeFieldsGrid;
		add: (self newLabelWithText: 'Elegir personaje participante');
		add: participantPickList expand: true;
		add: participantsRow;
		add: episodeParticipantsList expand: true;
		add: (self newLabelWithText: 'Narración (markdown)');
		add: episodeNarrationField expand: true;
		yourself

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
	selectedStyle := nil.
	characterNameField text: character name.
	characterBirthDateField text: character birthDate.
	characterBirthPlaceField text: character birthPlace.
	characterDeathDateField text: character deathDate.
	characterDeathPlaceField text: character deathPlace.
	characterBiographyField text: character biography.
	self refreshCharacterStyles.
	self refreshCharacterMasters.
	self refreshParticipantPicker.
	notebookPresenter selectPageIndex: 1

]

{ #category : 'events' }
LogosSheetView >> eventEpisodeSelected: anAnnouncement [

	book := anAnnouncement book.
	episode := anAnnouncement episode.
	character := nil.
	selectedParticipant := nil.
	participantCandidate := nil.
	episodeTitleField text: episode title.
	episodeDateField text: episode date.
	episodePlaceField text: episode place.
	episodeContextField text: episode context.
	episodeImpactField text: episode impact.
	episodeNarrationField text: episode narration.
	self refreshEpisodeParticipants.
	self refreshParticipantPicker.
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
	characterBiographyField := self instantiate: SeEditorPresenter.
	characterBiographyField addStyle: 'editor'.
	characterBiographyField language: 'markdown'.
	episodeTitleField := self instantiate: SpTextPresenter.
	episodeDateField := self instantiate: SpTextPresenter.
	episodePlaceField := self instantiate: SpTextPresenter.
	episodeContextField := self instantiate: SpTextPresenter.
	episodeImpactField := self instantiate: SpTextPresenter.
	episodeNarrationField := self instantiate: SeEditorPresenter.
	episodeNarrationField addStyle: 'editor'.
	episodeNarrationField language: 'markdown'

]

{ #category : 'initialization' }
LogosSheetView >> instantiateLists [

	                                                                                     characterStylesList := self
		                                                                                                            newEasyTreeListView
		                                                                                                            addStyle: 'stTree';
		                                                                                                            roots: #(  );
		                                                                                                            children: [
			                                                                                                            :eachItem | #(  ) ];
		                                                                                                            display: [ :eachItem |
			                                                                                                            eachItem asString ];
		                                                                                                            yourself.
	                                                                                     characterStylesInput := self instantiate:
		                                                                                                             SpTextPresenter.
	                                                                                     characterMastersList := self
		                                                                                                             newEasyTreeListView
		                                                                                                             addStyle: 'stTree';
		                                                                                                             roots: #(  );
		                                                                                                             children: [
			                                                                                                             :eachItem | #(  ) ];
		                                                                                                             display: [
			                                                                                                             :eachItem |
			                                                                                                             eachItem
				                                                                                                             displayName ];
		                                                                                                             yourself.
	                                                                                     episodeParticipantsList := self
		                                                                                                                newEasyTreeListView
		                                                                                                                addStyle:
			                                                                                                                'stTree';
		                                                                                                                roots: #(  );
		                                                                                                                children: [
			                                                                                                                :eachItem |
			                                                                                                                #(  ) ];
		                                                                                                                display: [
			                                                                                                                :eachItem |
			                                                                                                                eachItem
				                                                                                                                displayName ];
		                                                                                                                yourself.
	                                                                                     participantPickList := self
		                                                                                                            newEasyTreeListView
		                                                                                                            addStyle: 'stTree';
		                                                                                                            roots: #(  );
		                                                                                                            children: [
			                                                                                                            :eachItem | #(  ) ];
		                                                                                                            display: [ :eachItem |
			                                                                                                            eachItem
				                                                                                                            displayName ];
		
		                                                                                                            whenSelectedItemChangedDo: [
			                                                                                                            :eachCandidate |
			                                                                                                            participantCandidate := eachCandidate ];
		                                                                                                            yourself.
	                                                                                     characterStylesList
		                                                                                     whenSelectedItemChangedDo: [ :eachStyle |
		                                                                                     selectedStyle := eachStyle ].
	                                                                                     episodeParticipantsList
		                                                                                     whenSelectedItemChangedDo: [
		                                                                                     :eachParticipant |
		                                                                                     selectedParticipant := eachParticipant ]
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

{ #category : 'accessing' }
LogosSheetView >> participantCandidate [

	^ participantCandidate

]

{ #category : 'accessing' }
LogosSheetView >> participantCandidate: aLogosCharacter [
	participantCandidate := aLogosCharacter

]

{ #category : 'accessing' }
LogosSheetView >> participantPickList [

	^ participantPickList

]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterMasters [

	characterMastersList roots: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character knownMasters asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterStyles [

	characterStylesList roots: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character styles asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipants [

	episodeParticipantsList roots: (episode
		ifNil: [ #(  ) ]
		ifNotNil: [ episode participants asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipantsDropList [

	episodeParticipantsDropList items: (book
		ifNil: [ #(  ) ]
		ifNotNil: [ book characters ])

]

{ #category : 'updating' }
LogosSheetView >> refreshParticipantPicker [

	participantPickList roots: (book
		ifNil: [ #(  ) ]
		ifNotNil: [ book characters asArray ])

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
LogosSheetView >> removeCharacterStyle: aString [

	character ifNil: [ ^ self ].
	character styles remove: aString ifAbsent: [ nil ].
	self refreshCharacterStyles

]

{ #category : 'actions' }
LogosSheetView >> removeEpisodeParticipant: aLogosCharacter [

	episode ifNil: [ ^ self ].
	episode participants remove: aLogosCharacter ifAbsent: [ nil ].
	self refreshEpisodeParticipants

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedCharacterStyle [

	selectedStyle ifNil: [ ^ self ].
	self removeCharacterStyle: selectedStyle.
	selectedStyle := nil

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedEpisodeParticipant [

	selectedParticipant ifNil: [ ^ self ].
	self removeEpisodeParticipant: selectedParticipant.
	selectedParticipant := nil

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

{ #category : 'accessing' }
LogosSheetView >> selectedParticipant [

	^ selectedParticipant

]

{ #category : 'accessing' }
LogosSheetView >> selectedParticipant: aLogosCharacter [
	selectedParticipant := aLogosCharacter

]

{ #category : 'accessing' }
LogosSheetView >> selectedStyle [

	^ selectedStyle

]

{ #category : 'accessing' }
LogosSheetView >> selectedStyle: aString [
	selectedStyle := aString

]
