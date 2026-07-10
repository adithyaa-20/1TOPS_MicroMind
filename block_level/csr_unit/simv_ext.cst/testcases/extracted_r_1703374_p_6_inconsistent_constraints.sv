class c_1703374_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703374_6;
    c_1703374_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx0xzz0zx1zxz0z11xx11xzzxzxzx0xxzxzxxxzzzxzxzzzzxzxxxxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
