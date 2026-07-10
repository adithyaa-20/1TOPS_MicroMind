class c_1701799_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701799_6;
    c_1701799_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz100x1101z0xzz0x0x00z0xzx10zx1xzxxxxxxxxxxzzxzxzxzzzzxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
