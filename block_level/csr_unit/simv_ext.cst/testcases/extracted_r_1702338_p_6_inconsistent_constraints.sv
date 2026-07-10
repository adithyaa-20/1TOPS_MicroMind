class c_1702338_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702338_6;
    c_1702338_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zz11xx0z01xx1z1xxx0xz0z011z1xzzzzzxzzxzzzxxxzzxxxzzxxzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
