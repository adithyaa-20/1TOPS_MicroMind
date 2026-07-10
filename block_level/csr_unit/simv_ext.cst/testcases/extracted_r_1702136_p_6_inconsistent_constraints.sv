class c_1702136_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702136_6;
    c_1702136_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zz00z10z1x1101000xx0z01x10x1zxzzxzxxzzzzzzxxzzzzxxzxxzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
