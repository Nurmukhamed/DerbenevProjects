using System;
using System.Data;
using System.Drawing;
using System.Drawing.Imaging;
using System.Reflection;
using System.Collections;
using System.Threading;
using System.Windows.Forms;
using UtilityLibrary.General;
using UtilityLibrary.Win32;
using RComponents.Win32;
using System.Text.RegularExpressions;
using System.Runtime.InteropServices;

namespace RComponents.Utils
{
	/// <summary>
	/// Summary description for GUIUtils.
	/// </summary>
	public class GUIUtils
	{
		delegate void InfoHandler(params object[] pars);

		// excel export variables
		object m_excel = null;
		RDataGrid m_dataGrid = null;
		ProgressForm m_progressForm = null;
		InfoHandler m_updateProgress = null;
		InfoHandler m_doneProgress = null;
		Thread m_parentThread = null;
		Form m_parentForm = null;
		double m_progressStep = 0;

		static public bool GetChildFocus(Control own)
		{
			if (own.Focused)
				return own.Focused;
			else
			{
				bool fcsd = false;
				foreach(Control ctrl in own.Controls)
					fcsd = fcsd || GetChildFocus(ctrl);
				return fcsd;
			}
		}

		static public bool SetChildFocus(Control own)
		{
			bool fcsd = false;
			int K = int.MaxValue;
			Control ctrlToFocus = null;
			foreach(Control ctrl in own.Controls)
			{
				fcsd = fcsd || own.Focused;
				if (fcsd == false) fcsd = fcsd || GetChildFocus(ctrl);
				if (K > ctrl.TabIndex && ctrl.Visible && ctrl.Enabled &&
					ctrl is Label == false)
				{
					K = ctrl.TabIndex;
					ctrlToFocus = ctrl;
				}
			}
			if (fcsd == false && ctrlToFocus != null)
			{
				if (ctrlToFocus.Controls.Count > 0)
				{
					if (SetChildFocus(ctrlToFocus) == false)
						ctrlToFocus.Focus();
					return true;
				}
				else
				{
					ctrlToFocus.Focus();
					return true;
				}
			}
			return fcsd;
		}

		static private int GetScaledValue(int min, int max, int value, Size size)
		{
			int scaledValue = value;
			scaledValue = (value-min)*size.Width/(max - min);
			return scaledValue;
		}
		
		static public void DrawStandardForegroundSegmented(int min, int max, int value,
			Graphics g, Rectangle windowRect, Color foregroundColor)
		{
			if(min < max && value >= min && value <= max)
			{
				// The progress control won't allow its height to be anything other than
				// and even number since the width of the segment needs to be a perfect 3/4
				// of the control (height - 4) -- Four pixels are padding --
				int segmentWidth = (windowRect.Height-4)*3/4;
				segmentWidth -= 2;
	                        
				Rectangle segmentRect = new Rectangle(2, 
					windowRect.Top + 2, segmentWidth, windowRect.Height-4);
			
				int progressWidth = (GetScaledValue(min, max, value, windowRect.Size) - 2);
				if ( progressWidth < 0 ) progressWidth = 0;
				for ( int i = 0; i < progressWidth; i += segmentRect.Width+2 )
				{
					if ( i+segmentRect.Width+2 > progressWidth && (i+segmentRect.Width+2 > windowRect.Width-4) ) 
					{
						// if we are about to leave because next segment does not fit
						// draw the portion that fits
						int partialWidth = progressWidth-i-2;
						g.FillRectangle(new SolidBrush(foregroundColor), 
							segmentRect.Left+windowRect.Left+i, segmentRect.Top, partialWidth, segmentRect.Height);
						break;
					}
					g.FillRectangle(new SolidBrush(foregroundColor), segmentRect.Left+windowRect.Left+i,
						segmentRect.Top, segmentRect.Width, segmentRect.Height);
				}
			}
		}

		static public void DrawStandardForegroundSmooth(int min, int max, int value,
			Graphics g, Rectangle windowRect,
			Color foregroundColor, Color progressTextColor, Color progressTextHiglightColor,
			Font font)
		{
			if(min < max && value >= min && value <= max)
			{
				int progressWidth = (GetScaledValue(min, max, value, windowRect.Size) - 4);
				g.FillRectangle(new SolidBrush(foregroundColor), windowRect.Left + 2, windowRect.Top+2, 
					progressWidth, windowRect.Height-4);

				int percent = GetScaledValue(min, max, value, windowRect.Size)*100/windowRect.Width;
				string percentageValue = percent.ToString() + " " + "%";	
				Size size = TextUtil.GetTextSize(g, percentageValue, font);
			
				// Draw first part of the text in hightlight color in case it needs to be
				Rectangle clipRect = new Rectangle(windowRect.Left + 2, windowRect.Top+2,
					progressWidth, windowRect.Height-4);
				Point pos = new Point((windowRect.Width - size.Width)/2, (windowRect.Height - size.Height)/2);
				pos.Offset(windowRect.X, windowRect.Y);
				g.Clip = new Region(clipRect);
				Color textColor = progressTextHiglightColor;
				if ( textColor == Color.Empty )
					textColor = SystemColors.HighlightText;
				g.DrawString(percentageValue, font, new SolidBrush(textColor), pos);

				// Draw rest in control text color if it needs to be
				clipRect = new Rectangle(windowRect.Left+progressWidth+2, windowRect.Top+2,
					windowRect.Width, windowRect.Height-4);
				g.Clip = new Region(clipRect);
				textColor = progressTextColor;
				if ( textColor == Color.Empty )
					textColor = SystemColors.ControlText;
				g.DrawString(percentageValue, font, new SolidBrush(textColor), pos);
			}
		}

		static private DrawTextFormatFlags GetTextAlignFlags(HorizontalAlignment ha)
		{
			DrawTextFormatFlags flags = 0;
			switch(ha)
			{
				case(HorizontalAlignment.Center):
					flags = DrawTextFormatFlags.DT_CENTER;
					break;
				case(HorizontalAlignment.Left):
					flags = DrawTextFormatFlags.DT_LEFT;
					break;
				case(HorizontalAlignment.Right):
					flags = DrawTextFormatFlags.DT_RIGHT;
					break;
			}
			return flags;
		}

		static public void DrawRect(Graphics gr, int width, int height,
			string text, HorizontalAlignment textAlign, Font font,
			Color backColor, Color foreColor,
			BorderStyle borderStyle, Color borderColor, int borderPadWidth)
		{
			DrawRect(gr, width, height, text, textAlign, font, backColor, foreColor,
				borderStyle, borderColor, borderPadWidth, null, -1);
		}

		static public void DrawRect(Graphics gr, int width, int height,
			string text, HorizontalAlignment textAlign, Font font,
			Color backColor, Color foreColor,
			BorderStyle borderStyle, Color borderColor, int borderPadWidth,
			ImageList imageList, int imageIndex)
		{
			Rectangle rect = new Rectangle();
			DrawRect(gr, width, height, text, textAlign, font, backColor, foreColor,
				borderStyle, borderColor, borderPadWidth, imageList, imageIndex,
				0, ref rect);
		}
		
		static public void DrawRect(Graphics gr, int width, int height,
			string text, HorizontalAlignment textAlign, Font font,
			Color backColor, Color foreColor,
			BorderStyle borderStyle, Color borderColor, int borderPadWidth,
			ImageList imageList, int imageIndex, DrawTextFormatFlags addFlags,
			ref Rectangle calcRect)
		{
			bool calcMode = (addFlags & DrawTextFormatFlags.DT_CALCRECT) == DrawTextFormatFlags.DT_CALCRECT;
			// custom painting
			Rectangle rct = new Rectangle(0, 0, width - 1, height - 1);
			if(borderStyle == BorderStyle.FixedSingle)
			{
				if(calcMode == false)
				{
					Pen pen = new Pen(new SolidBrush(borderColor));
					gr.DrawRectangle(pen, rct);
				}
				rct.Inflate(-1, -1);
			}
			rct.Inflate(-borderPadWidth, -borderPadWidth);
			// draw image if needed
			if(imageList != null && imageIndex >= 0)
			{
				Image img = imageList.Images[imageIndex];
				int h = rct.Bottom - rct.Top; 
				if(h < img.Height)
				{
					int w = img.Width * h / img.Height;
					Rectangle rct2 = new Rectangle(rct.Left, rct.Top, w, h);
					if(calcMode == false)
						gr.DrawImage(img, rct2);
					rct.X += w + borderPadWidth;
					rct.Width -= w + borderPadWidth;
				}
				else
				{
					int w = img.Width;
					int shift = (h - img.Height) / 2;
					Rectangle rct2 = new Rectangle(rct.Left + shift, rct.Top + shift,
						img.Width, img.Height);
					if(calcMode == false)
						gr.DrawImageUnscaled(img, rct2);
					rct.X += w + shift * 2 + borderPadWidth;
					rct.Width -= w + shift * 2 + borderPadWidth;
				}
			}
			// draw text
			IntPtr dc = gr.GetHdc();
			try
			{
				int oldBkClr = WinAPI.SetBkColor(dc, ColorTranslator.ToWin32(backColor));
				int oldTextClr = WinAPI.SetTextColor(dc, ColorTranslator.ToWin32(foreColor));
				WindowsAPI.SelectObject(dc, font.ToHfont());
				RECT rect; rect.left = rct.Left; rect.top = rct.Top;
				rect.right = rct.Right; rect.bottom = rct.Bottom;
				DrawTextFormatFlags flags = DrawTextFormatFlags.DT_WORDBREAK |
					addFlags |
					GetTextAlignFlags(textAlign);
				WindowsAPI.DrawText(dc, text, text.Length, ref rect, (int)flags);
				WinAPI.SetBkColor(dc, oldBkClr);
				WinAPI.SetTextColor(dc, oldTextClr);
				// if addFlags contain DrawTextFormatFlags.DT_CALCRECT
				if(calcMode)
				{
					calcRect.X = 0;
					calcRect.Y = 0;
					calcRect.Width = rect.right + borderPadWidth;
					calcRect.Height = rect.bottom + borderPadWidth;
					if(borderStyle == BorderStyle.FixedSingle)
					{
						calcRect.Width += 2;
						calcRect.Height += 2;
					}
				}
			}
			finally
			{
				gr.ReleaseHdc(dc);
			}
		}

		static public void DrawButton(Graphics gr, bool downState, Rectangle rect,
			Image img, Color transparentColor, Color replaceColor)
		{
			gr.FillRectangle(new SolidBrush(replaceColor), rect);
			Border3DStyle state = Border3DStyle.Raised;
			if(downState)
				state = Border3DStyle.Flat;
			ControlPaint.DrawBorder3D(gr, rect, state);
			if(img != null)
			{
				Point pnt = new Point((rect.Width - img.Width) / 2,
					(rect.Height - img.Height) / 2);
				pnt.Offset(rect.Left, rect.Top);
				if(downState)
					pnt.Offset(1, 1);
				ImageAttributes ia = new ImageAttributes();
				ColorMap cm = new ColorMap();
				cm.OldColor = transparentColor;
				cm.NewColor = replaceColor;
				ia.SetRemapTable(new ColorMap[] {cm});
				gr.DrawImage(img, new Rectangle(pnt, new Size(img.Width, img.Height)),
					0, 0, img.Width, img.Height, GraphicsUnit.Pixel, ia);
			}
		}

		static public string GetGridColumnWidths(DataGrid grid)
		{
			if(grid.TableStyles != null && grid.TableStyles.Count > 0)
			{
				string res = "";
				DataGridTableStyle ts = grid.TableStyles[0];
				foreach(DataGridColumnStyle cs in ts.GridColumnStyles)
				{
					res += string.Format("[{0}] = {1}", cs.MappingName, cs.Width) + ";";
				}
				return res;
			}
			else
				return null;
		}

		static public void SetGridColumnWidths(DataGrid grid, string data)
		{
			if(grid.TableStyles != null && grid.TableStyles.Count > 0)
			{
				DataGridTableStyle ts = grid.TableStyles[0];
				Regex rex = new Regex(@"\[(?<MappingName>\w*)\](\s*)\=(\s*)(?<ColWidth>\w*);");
				Match match = rex.Match(data);
				while(match.Success)
				{
					DataGridColumnStyle cs = ts.GridColumnStyles[match.Groups["MappingName"].Value];
					if(cs != null)
						cs.Width = 
							Convert.ToInt32(((string)match.Groups["ColWidth"].Value).Trim());
					match = match.NextMatch();
				}
			}
		}

		public void ExportDataToExcel(Form parentForm, RDataGrid dataGrid)
		{
			// prepare events
			m_updateProgress = new InfoHandler(UpdateProgress);
			m_doneProgress = new InfoHandler(DoneProgress);
			//Get the excel object 
			Type excelType = Type.GetTypeFromProgID("Excel.Application");
			m_excel = Activator.CreateInstance(excelType);

			m_parentThread = Thread.CurrentThread;
			m_parentForm = parentForm;
			m_dataGrid = dataGrid;
			m_progressForm = new ProgressForm();
			m_progressForm.Text = "Экспорт данных";
			m_progressForm.Owner = parentForm;
			m_progressForm.lblInfo.Text = "Пожалуйста ждите.\r\nИдет экспорт данных в Excel";
			m_progressForm.pbProgress.Minimum = 0;
			DataView dv = GridUtils.DataView(m_dataGrid);
			m_progressForm.pbProgress.Maximum = dv.Count - 1;
			m_progressStep = (dv.Count - 1) / 100F;
			m_progressForm.pbProgress.Value = 0;
			Thread thr = new Thread(new ThreadStart(AsyncExcelExport));
			thr.Start();
			Thread.Sleep(0);
			if(m_progressForm.ShowDialog() == DialogResult.Cancel)
			{
				thr.Abort();
				thr.Join();
			}
			else
			{
				thr.Join();
			}

			Marshal.ReleaseComObject(m_excel);
			m_excel = null;
			GC.Collect();
			GC.WaitForPendingFinalizers();
		}

		private void AsyncExcelExport()
		{
			try
			{
				Hashtable pars = new Hashtable();
				// set proper culture info
				System.Threading.Thread.CurrentThread.CurrentCulture =
					System.Globalization.CultureInfo.CreateSpecificCulture("en-US");
				// Excel.Workbooks.Add();
				LateBinding.Run(m_excel, "Workbooks.Add()", null);
				// Excel.Visible = false;
				pars["@Visible"] = false;
				LateBinding.Run(m_excel, "Visible = @Visible", pars);
				// sht = Excel.ActiveSheet;
				object sht = LateBinding.Run(m_excel, "ActiveSheet", null);
				// export column names
				DataView dv = GridUtils.DataView(m_dataGrid);
				DataGridTableStyle ts = m_dataGrid.TableStyles[dv.Table.TableName];
				int I = 1;
				ArrayList al = new ArrayList();
				foreach(DataGridColumnStyle clm in ts.GridColumnStyles)
					if(dv.Table.Columns.IndexOf(clm.MappingName) != -1)
					{
						// sht.Cells[1, I].Value = clm.HeaderText;
						pars.Clear();
						pars["@I"] = I;
						pars["@Value"] = clm.HeaderText;
						LateBinding.Run(sht, "Cells[1, @I].Value = @Value", pars);

						al.Add(clm.MappingName);
						I++;
					}
				// make column names bold
				if(al.Count > 0)
				{
					// sht.Range[sht.Cells[1, 1], sht.Cells[1, I]].Font.Bold = true;
					pars.Clear();
					pars["@I"] = I - 1;
					pars["@Bold"] = true;
					LateBinding.Run(sht, "Range[Cells[1, 1], Cells[1, @I]].Font.Bold = @Bold", pars);
				}
	
				// export rows to Excel
				int K = 2;
				foreach(DataRowView row in dv)
				{
					I = 1;
					foreach(string colName in al)
					{
						// sht.Cells[K, I].Value = clm.HeaderText;
						pars.Clear();
						pars["@I"] = I;
						pars["@K"] = K;
						pars["@Value"] = row[colName] is string ? row[colName].ToString().Trim() :
							row[colName] is bool ? (bool)row[colName] == true ? "Да" : "" :
							row[colName];
						LateBinding.Run(sht, "Cells[@K, @I].Value = @Value", pars);
						I++;
					}
					if((K - 2) % m_progressStep < 1)
						m_parentForm.Invoke(m_updateProgress, new object[] {new object[] {K - 2}});
					K++;
				}
				// format Excel worksheet
				// set columns width by autofit
				// sht.Cells.Select();
				LateBinding.Run(sht, "Cells.Select()", null);
				// sht.Cells.EntireColumn.AutoFit();
				LateBinding.Run(sht, "Cells.EntireColumn.AutoFit()", null);

				// select diapasone
				// Excel.Selection.End[xlToLeft].Select();
				const uint xlToLeft = 0xFFFFEFC1;
				pars.Clear();
				pars["@xlToLeft"] = xlToLeft;
				LateBinding.Run(m_excel, "Selection.End[@xlToLeft].Select()", pars);
				// Excel.Selection.End[xlUp].Select;
				const uint xlUp = 0xFFFFEFBE;
				pars.Clear();
				pars["@xlUp"] = xlUp;
				LateBinding.Run(m_excel, "Selection.End[@xlUp].Select()", pars);
				// sht.Range[sht.ActiveCell.Address, sht.ActiveCell.SpecialCells(xlLastCell).Address].Select();
				const uint xlLastCell = 0x0000000B;
				pars.Clear();
				pars["@xlLastCell"] = xlLastCell;
				pars["@Excel"] = m_excel;
				LateBinding.Run(sht, "Range[@Excel.ActiveCell.Address, "+
					"@Excel.ActiveCell.SpecialCells(@xlLastCell).Address].Select()", pars);
				// set border to selection
				// Excel.Selection.Borders.Weight = xlThin;
				const uint xlThin = 0x00000002;
				pars.Clear();
				pars["@xlThin"] = xlThin;
				LateBinding.Run(m_excel, "Selection.Borders.Weight = @xlThin", pars);
				// reset selection
				// Excel.ActiveCell.Select;
				LateBinding.Run(m_excel, "ActiveCell.Select()", null);
			
				// close progress form
				m_parentForm.Invoke(m_doneProgress, new object[] {null});
				// Excel.Visible = true;
				pars.Clear();
				pars["@Visible"] = true;
				LateBinding.Run(m_excel, "Visible = @Visible", pars);
			}
			catch
			{
				Hashtable pars = new Hashtable();
				pars["@Save"] = false;
				LateBinding.Run(m_excel, "ActiveWorkbook.Close(@Save)", pars);
				LateBinding.Run(m_excel, "Quit()", null);
			}
		}

		void UpdateProgress(params object[] pars)
		{
			m_progressForm.pbProgress.Value = (int)pars[0];
		}

		void DoneProgress(params object[] pars)
		{
			m_progressForm.DialogResult = DialogResult.OK;
			m_progressForm.Close();
		}

	}
}
