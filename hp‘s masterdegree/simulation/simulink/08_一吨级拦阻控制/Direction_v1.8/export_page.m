function export_page()
A=readtable('window.csv');F=readtable('feedforward.csv');
s=strrep(fileread('page.html'),'__DATA__',jsonencode(table2struct(A)));
s=strrep(s,'__OPEN__',jsonencode(table2struct(F)));
f=fopen('compare.html','w','n','UTF-8');cleanup=onCleanup(@()fclose(f));fprintf(f,'%s',s);
end
