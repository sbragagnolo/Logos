Extension { #name : 'PulsarBaseView' }

{ #category : '*Logos' }
PulsarBaseView class >> mustStayOpen [
	"Answer whether this kind of view must stay open while the browser refreshes the workspace: the editor and the character sheet panels do; the book view and the cast view are rebuilt instead."

	^ self name = #LogosEditorView or: [ self name = #LogosSheetView ]
]
