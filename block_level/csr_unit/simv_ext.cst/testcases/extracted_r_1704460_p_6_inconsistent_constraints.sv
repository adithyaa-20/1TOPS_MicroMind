class c_1704460_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704460_6;
    c_1704460_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010xxzxx001z01zx11xz0xx0110xxxxxxxzzzxzzzxxxzzzxxzxzxxxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
