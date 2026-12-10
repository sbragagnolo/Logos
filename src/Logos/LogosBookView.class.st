"
I am the panelized book view of the Logos browser: I show the book parts and chapters in an easy tree and, when a chapter is selected, I announce it with a LogosChapterSelected so the editor panel loads it.
"
Class {
	#name : 'LogosBookView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'libraryPresenter'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosBookView class >> defaultPanelPosition [

	^ SpPanelPosition startArea
		  row: 1;
		  yourself
]

{ #category : 'initialization' }
LogosBookView >> initializePresenters [

	super initializePresenters.
	self addStyle: 'logosBookView'.
	libraryPresenter := self newEasyTreeListView
		                    addStyle: 'stTree';
		                    roots: self treeRoots;
		                    children: [ :item | item treeChildren ];
		                    display: [ :item | item title ];
		                    whenSelectedItemChangedDo: [ :item | item ifNotNil: [ item activateOn: self ] ].
	self layout: (SpBoxLayout newTopToBottom
			 add: libraryPresenter expand: true;
			 yourself)
]

{ #category : 'accessing' }
LogosBookView >> libraryPresenter [

	^ libraryPresenter
]

{ #category : 'announcing' }
LogosBookView >> notifyChapterSelection: aLogosChapter [
	                                                                                     "Announce the selected chapter together with its book, so the editor can reach the persistence layer."

	                                                                                     self notificationCenter announce:
		                                                                                     (LogosChapterSelected
			                                                                                      on: aLogosChapter
			                                                                                      book: self model)
]

{ #category : 'private' }
LogosBookView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'private' }
LogosBookView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Libro' ]
]

{ #category : 'private' }
LogosBookView >> treeRoots [

	^ model isNil
		  ifTrue: [ #(  ) ]
		  ifFalse: [ model treeChildren ]
]

{ #category : 'updating' }
LogosBookView >> updatePresenter [

	super updatePresenter.
	libraryPresenter roots: self treeRoots
]
