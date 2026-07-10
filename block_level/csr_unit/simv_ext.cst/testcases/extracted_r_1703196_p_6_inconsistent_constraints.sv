class c_1703196_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703196_6;
    c_1703196_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x000x001xzxx10zx1x11xz11z0x0xzxxzxxxxxzxxxzzzxzxxzzxxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
