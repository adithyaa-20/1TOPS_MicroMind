class c_1702174_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702174_6;
    c_1702174_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzxz1x111xxzz101xxz1zx01x10x00xxxxzxxxzxzzzzzzxxzzzzxxxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
