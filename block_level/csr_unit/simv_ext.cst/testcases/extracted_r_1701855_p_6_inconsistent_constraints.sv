class c_1701855_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701855_6;
    c_1701855_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11z01xzx101x0zx1zxx11xz0x10xzxxzxxxxxzzzzzzzxzxxxzxxxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
