class c_1700155_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700155_6;
    c_1700155_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00z0x11xx111x10xz1zx10x01zx001xzxxzzxzxzzxzzxzzxxzzxzxxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
