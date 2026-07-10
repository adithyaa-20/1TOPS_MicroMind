class c_1700548_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700548_6;
    c_1700548_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xxxx0z001x10zxxzz1z1xz1zx010xxzxxzzzxzzzzxxxxzzzxxxxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
