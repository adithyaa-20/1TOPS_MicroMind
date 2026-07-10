class c_1700272_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700272_6;
    c_1700272_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx1xxx10xx0zz001zz0x1x1zzz010xzzxzxzxxzzxxxzzzxxxzxxxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
