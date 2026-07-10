class c_1705010_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705010_6;
    c_1705010_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1xz1x001z0111z10x0xzz010111xzxxzxxzxxxxxxzxxzzzzxzzzxzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
