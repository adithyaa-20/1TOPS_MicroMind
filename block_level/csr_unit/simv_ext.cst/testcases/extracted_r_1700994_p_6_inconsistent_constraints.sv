class c_1700994_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700994_6;
    c_1700994_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz00zzz011zxxxx00001xzzx0x1x11zzxzxxxzxxxzxzzzxxzzzxxxxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
