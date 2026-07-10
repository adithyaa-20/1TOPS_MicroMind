class c_1702011_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702011_6;
    c_1702011_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx01xxz0xzzz01zzz1x101zx01zx01xzzzxzxzxxzxzxxzxzxxxxxzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
