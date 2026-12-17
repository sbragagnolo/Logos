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
		'exportButton',
		'exportRequest',
		'preferredFolder',
		'dialogWindow',
		'acceptBlock',
		'destinationLabel',
		'destinationFolder'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'actions' }
LogosExportDialog >> accept [
	"Build the request with options and the destination folder; hand this dialog to the accept callback."
	destinationFolder ifNil: [ ^ self ].
	exportRequest := Dictionary new
		at: #format put: (self formatSymbol);
		at: #directory put: destinationFolder;
		at: #book put: bookCheckbox state;
		at: #characters put: charactersCheckbox state;
		at: #episodes put: episodesCheckbox state;
		yourself.
	acceptBlock ifNotNil: [ :acceptCallback | acceptCallback cull: self ]
]

{ #category : 'accessing' }
LogosExportDialog >> bookCheckbox [

	^ bookCheckbox
]

{ #category : 'accessing' }
LogosExportDialog >> charactersCheckbox [

	^ charactersCheckbox
]

{ #category : 'actions' }
LogosExportDialog >> confirmExport [
	"Headless/test entry: same as pressing Export."

	self accept
]

{ #category : 'accessing' }
LogosExportDialog >> defaultFolder: aFileRef [
	"Remember the folder shown at open time."
	preferredFolder := aFileRef
]

{ #category : 'accessing' }
LogosExportDialog >> destinationFolder [

	^ destinationFolder
]

{ #category : 'accessing' }
LogosExportDialog >> destinationFolder: aFileReference [
	"Remember the destination folder chosen by the user before the dialog opens and show it."
	destinationFolder := aFileReference.
	destinationLabel label: aFileReference pathString
]

{ #category : 'accessing' }
LogosExportDialog >> destinationLabel [

	^ destinationLabel
]

{ #category : 'accessing' }
LogosExportDialog >> episodesCheckbox [

	^ episodesCheckbox
]

{ #category : 'accessing' }
LogosExportDialog >> exportRequest [
	"Answer the export request dictionary, or nil when the dialog was cancelled."
	^ exportRequest
]

{ #category : 'accessing' }
LogosExportDialog >> formatList [

	^ formatList
]

{ #category : 'accessing' }
LogosExportDialog >> formatSymbol [
	"Answer the format symbol of the selected format item; markdown by default."
	^ formatList selectedItem = 'PDF (.pdf)'
		ifTrue: [ #pdf ]
		ifFalse: [ #md ]
]

{ #category : 'initialization' }
LogosExportDialog >> initializeDialogWindow: aDialogWindowPresenter [
	"Provide the Cancel and Export buttons of the modal window."
	aDialogWindowPresenter
		addButton: 'Cancel' do: [ :presenter |
			presenter triggerCancelAction.
			presenter close ];
		addDefaultButton: 'Export' do: [ :presenter |
			self accept.
			presenter triggerOkAction.
			presenter beOk;
			close ]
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
	formatList := self instantiate: SpEasyTreeListViewPresenter.
	formatList addStyle: 'stTree'.
	formatList roots: #('Markdown (.md)' 'PDF (.pdf)').
	formatList children: [ :each | #( ) ].
	formatList display: [ :each | each ].
	destinationLabel := self instantiate: SpLabelPresenter.
	destinationLabel label: ''.
	self layout: (SpBoxLayout newTopToBottom
		add: (self newLabelWithText: 'Export into:');
		add: destinationLabel;
		add: (self newLabelWithText: 'Format');
		add: formatList withConstraints: [ :eachConstraint | eachConstraint height: 70 ];
		add: (self newLabelWithText: 'Include');
		add: bookCheckbox;
		add: charactersCheckbox;
		add: episodesCheckbox;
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
LogosExportDialog >> onAccept: aBlock [
	"Store the callback evaluated when the dialog is confirmed."

acceptBlock := aBlock. ^ self
]
