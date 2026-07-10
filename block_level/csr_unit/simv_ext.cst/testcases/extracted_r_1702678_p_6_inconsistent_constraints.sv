class c_1702678_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702678_6;
    c_1702678_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx101z0x1xx0zxz11011011000zzx1zxzxxzzzzzzzxxzxxxxzxzzzxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
