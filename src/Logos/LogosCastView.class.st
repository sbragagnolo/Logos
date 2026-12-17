"
I am the cast index panel of the Logos browser: an easy tree with two labeled sections, Personajes and Episodios, fed by the book; activating a character or episode announces it with LogosCharacterSelected or LogosEpisodeSelected so the sheet view loads it.
"
Class {
	#name : 'LogosCastView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'castPresenter'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosCastView class >> defaultPanelPosition [

	^ SpPanelPosition startArea
		row: 2;
		yourself

]

{ #category : 'accessing' }
LogosCastView >> castPresenter [

	^ castPresenter

]

{ #category : 'private' }
LogosCastView >> castSections [

	^ Array
		  with: (LogosCastSection titled: 'Characters' entities: model characters)
		  with: (LogosCastSection titled: 'Episodes' entities: model episodes)
]

{ #category : 'initialization' }
LogosCastView >> initializePresenters [

	super initializePresenters.
	self addStyle: 'logosCastView'.
	castPresenter := self newEasyTreeListView
		addStyle: 'stTree';
		roots: self treeRoots;
		children: [ :eachItem | eachItem treeChildren ];
		display: [ :eachItem | eachItem displayName ];
		whenSelectedItemChangedDo: [ :eachItem |
			eachItem ifNotNil: [ eachItem activateOn: self ] ].
	self layout: (SpBoxLayout newTopToBottom
		add: castPresenter expand: true;
		yourself)

]

{ #category : 'announcing' }
LogosCastView >> notifyCharacterSelection: aLogosCharacter [
	"Announce the selected character together with its book, so the sheet view can load and edit it."

	self notificationCenter announce: (LogosCharacterSelected on: aLogosCharacter book: self model)

]

{ #category : 'announcing' }
LogosCastView >> notifyEpisodeSelection: aLogosEpisode [
	"Announce the selected episode together with its book, so the sheet view can load and edit it."

	self notificationCenter announce: (LogosEpisodeSelected on: aLogosEpisode book: self model)

]

{ #category : 'private' }
LogosCastView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle

]

{ #category : 'private' }
LogosCastView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Characters and episodes' ]
]

{ #category : 'private' }
LogosCastView >> treeRoots [

	^ model isNil
		ifTrue: [ #(  ) ]
		ifFalse: [ self castSections ]

]

{ #category : 'updating' }
LogosCastView >> updatePresenter [

	super updatePresenter.
	castPresenter roots: self treeRoots

]
