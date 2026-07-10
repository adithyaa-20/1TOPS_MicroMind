class c_1701308_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701308_6;
    c_1701308_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zxzzz1zzzzx1x0z10z00zxx11zxzzxxzxzzxxzxzzxzxxzxxzzzxzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
