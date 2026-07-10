class c_1705122_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705122_6;
    c_1705122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xzz1zx01100111z011x1xxxxxzz0xzzxzxzxxxzzxzxzzxzzzxzxxzxxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
