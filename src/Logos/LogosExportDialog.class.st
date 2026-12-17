"
Modal dialog to export the Wutan book to Markdown or PDF.

Lets the user choose the format (markdown or pdf), whether to export the book, the characters and/or the episodes, and the destination directory. After the dialog is closed with Export, the request answers a dictionary with #format, #directory, #book, #characters and #episodes; nil when the dialog was cancelled.
"
Class {
	#name : 'LogosExportDialog',
	#superclass : 'SpPresenter',
	#instVars : [
		'bookCheckbox',
		'charactersCheckbox',
		'episodesCheckbox',
		'formatList',
		'folderField',
		'chooseFolderButton',
		'exportButton',
		'exportRequest',
		'preferredFolder',
		'dialogWindow'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'accessing' }
LogosExportDialog >> bookCheckbox [

	^ bookCheckbox
]

{ #category : 'accessing' }
LogosExportDialog >> charactersCheckbox [

	^ charactersCheckbox
]

{ #category : 'actions' }
LogosExportDialog >> chooseFolder [
	"Open a directory chooser and put the chosen folder in the destination field."
	| dialog |
	dialog := StOpenDirectoryPresenter new.
	dialog title: 'Choose the export folder'.
	dialog openModal.
	dialog cancelled ifTrue: [ ^ self ].
	dialog selectedEntry ifNotNil: [ :eachEntry | folderField text: eachEntry pathString ]
]

{ #category : 'accessing' }
LogosExportDialog >> chooseFolderButton [

	^ chooseFolderButton
]

{ #category : 'actions' }
LogosExportDialog >> confirmExport [
	"Validate and close the dialog with the export request; nothing happens without a folder."
	folderField text trimBoth isEmpty ifTrue: [ ^ self ].
	exportRequest := Dictionary new
		at: #format put: (self formatSymbol);
		at: #directory put: (folderField text trimBoth asFileReference);
		at: #book put: bookCheckbox state;
		at: #characters put: charactersCheckbox state;
		at: #episodes put: episodesCheckbox state;
		yourself.
	self window ifNotNil: [ :w | w close ]
]

{ #category : 'accessing' }
LogosExportDialog >> defaultFolder: aFileRef [
	"Remember the folder shown at open time."
	preferredFolder := aFileRef
]

{ #category : 'accessing' }
LogosExportDialog >> episodesCheckbox [

	^ episodesCheckbox
]

{ #category : 'accessing' }
LogosExportDialog >> exportButton [

	^ exportButton
]

{ #category : 'accessing' }
LogosExportDialog >> exportRequest [
	"Answer the export request dictionary, or nil when the dialog was cancelled."
	^ exportRequest
]

{ #category : 'accessing' }
LogosExportDialog >> folderField [

	^ folderField
]

{ #category : 'accessing' }
LogosExportDialog >> formatList [

	^ formatList
]

{ #category : 'accessing' }
LogosExportDialog >> formatSymbol [
	"Answer the format symbol of the selected list item."
	^ (formatList selectedItem = 'PDF (.pdf)')
		ifTrue: [ #pdf ]
		ifFalse: [ #md ]
]

{ #category : 'initialization' }
LogosExportDialog >> initializePresenters [
	super initializePresenters.
	bookCheckbox := self instantiate: SpCheckBoxPresenter.
	bookCheckbox label: 'Book'.
	bookCheckbox state: true.
	charactersCheckbox := self instantiate: SpCheckBoxPresenter.
	charactersCheckbox label: 'Characters (alphabetical)'.
	charactersCheckbox state: true.
	episodesCheckbox := self instantiate: SpCheckBoxPresenter.
	episodesCheckbox label: 'Episodes (newest first)'.
	episodesCheckbox state: true.
	formatList := self instantiate: SpDropListPresenter.
	formatList items: #('Markdown (.md)' 'PDF (.pdf)').
	formatList selectIndex: 1.
	folderField := self instantiate: SpTextPresenter.
	folderField text: (preferredFolder isNil ifTrue: [ '' ] ifFalse: [ preferredFolder pathString ]).
	chooseFolderButton := self instantiate: SpButtonPresenter.
	chooseFolderButton label: 'Choose folder...'.
	chooseFolderButton action: [ self chooseFolder ].
	exportButton := self instantiate: SpButtonPresenter.
	exportButton label: 'Export'.
	exportButton action: [ self confirmExport ].
	self layout: (SpBoxLayout newTopToBottom
		add: (self newLabelWithText: 'Export the book') ;
		add: bookCheckbox ;
		add: charactersCheckbox ;
		add: episodesCheckbox ;
		add: (self newLabelWithText: 'Format') ;
		add: formatList ;
		add: (self newLabelWithText: 'Destination folder') ;
		add: folderField ;
		add: chooseFolderButton ;
		add: exportButton ;
		yourself)
]

{ #category : 'widgets' }
LogosExportDialog >> newLabelWithText: aText [
	| newLabel |
	newLabel := self instantiate: SpLabelPresenter.
	newLabel label: aText.
	^ newLabel
]

{ #category : 'accessing' }
LogosExportDialog >> window [
	"The window presenter that opened this dialog, or nil before openModal; the export button closes it."

	^ dialogWindow
]

{ #category : 'accessing' }
LogosExportDialog >> window: aSpWindow [

	dialogWindow := aSpWindow
]
