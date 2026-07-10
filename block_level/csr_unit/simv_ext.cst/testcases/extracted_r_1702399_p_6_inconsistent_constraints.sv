class c_1702399_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702399_6;
    c_1702399_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111z00xzx1011z1x1zx0zzz1xz10x0xxzzzxxzxzzzzxzzzxxzxzzxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
