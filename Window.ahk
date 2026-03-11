class YunitWindow
{
	__new(instance)
	{
		; global YunitWindowTitle:='', YunitWindowEntries:='', YunitWindowStatusBar:=''
		width := 800
		height := 600
		MyGui := Gui(,"YUnit Output")
		MyGui.SetFont("s16", "Arial")
		MyGui.Add("Text", "x10 y1 h30 vYunitWindowTitle Center", "Test Results")
		
		hImageList := IL_Create()
		this.icons := {
			fail:    "Icon" IL_Add(hImageList, "shell32.dll", 132), ; red X
			issue:   "Icon" IL_Add(hImageList, "shell32.dll", 78),  ; yellow triangle with exclamation mark
			pass:    "Icon" IL_Add(hImageList, "shell32.dll", 301), ; green checkmark
			file:    'Icon' IL_Add(hImageList, "shell32.dll", 69),  ; file and arrow
			what:    'Icon' IL_Add(hImageList, "shell32.dll", 135), ; two sheets of paper
			extra:   'Icon' IL_Add(hImageList, "shell32.dll", 135), ; two sheets of paper
			message: 'Icon' IL_Add(hImageList, "shell32.dll", 135), ; two sheets of paper
		}
		
		MyGui.SetFont("s10")
		this.tv := MyGui.Add("TreeView","x10 y30 w" . (width-20) . " h" . (height-60) . " vYunitWindowEntries")
		this.tv.SetImageList(hImageList)
		
		MyGui.SetFont("s8")
		MyGui.Add("StatusBar","vYunitWindowStatusBar -Theme BackgroundGreen")
		MyGui.Opt("+Resize +MinSize320x200")
                MyGui.Title := "Yunit Testing"
		MyGui.Show("w" . width . " h" . height)
		MyGui.Opt("+LastFound")
		
		MyGui.OnEvent("Close", YUnit_OnClose) 
		MyGui.OnEvent("Size", YUnit_OnSize) 
		
		this.gui := MyGui
		
		this.Categories := Map()
		this.tests := {}
		this.tests.pass := 0
		this.tests.fail := 0
		Return this
	}
	
	Update(Category, TestName, Result)
	{
		static detail_icons := [this.icons.file, this.icons.what, this.icons.extra, this.icons.message]
		
		If !this.Categories.Has(Category)
			this.AddCategories(Category)
		Parent := this.Categories[Category]
		if Result is Error
		{
			this.tests.fail += 1
			hChildNode := this.tv.Add(TestName,Parent,this.icons.fail ' Expand')
			; str := "Line #" result.line ": " result.Message " (" result.File ")"
			detail_strings := ["(" result.line ") File: " result.File, 'What: ' result.What, 'Sepecifically: ' result.Extra, 'Message: ' result.Message]
			for str in detail_strings
				this.tv.Add(str,hChildNode, detail_icons[A_Index])
			
			this.gui["YunitWindowStatusBar"].Opt("+BackgroundRed")
			key := category
			pos := 1
			while (pos)
			{
				this.tv.Modify(this.Categories[key], "Expand " this.icons.issue)
				pos := InStr(key, ".", false, (VerCompare(A_AhkVersion, "2.0-a033") < 0) ? 0 : -1)
				key := SubStr(key, 1, pos-1)
			}
			this.tv.Modify(Parent, "Expand")
		}
		Else 
		{
			this.tests.pass += 1
			this.tv.Add(TestName,Parent,this.icons.pass ' Expand')
		}
		str := "Number of tests: " . this.tests.fail + this.tests.pass . " ( " . this.tests.fail . " failed / " . this.tests.pass . " passed)"
		this.gui["YunitWindowStatusBar"].text := str
		this.tv.Modify(this.tv.GetNext(), "VisFirst Expand")   ;// scroll the treeview back to the top
	}
	
	AddCategories(Categories)
	{
		Parent := 0
		Category := ""
		Categories_Array := StrSplit(Categories, ".")
		for k,v in Categories_Array
		{
			Category .= (Category == "" ? "" : ".") v
			If (!this.Categories.Has(Category))
				this.Categories[Category] := this.tv.Add(v, Parent, this.icons.pass ' Expand')
			Parent := this.Categories[Category]
		}
	}
}

YUnit_OnClose(Gui) {
  ExitApp
}

YUnit_OnSize(MyGui, EventInfo, Width, Height) {
  MyGui["YunitWindowTitle"].Move(,, Width, )
  MyGui["YunitWindowEntries"].Move(,, Width - 20, Height - 60)
  MyGui.Opt("+LastFound")
  DllCall("user32.dll\InvalidateRect", "uInt", WinExist(), "uInt", 0, "uInt", 1)
  Return
}

