class c_1704287_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704287_6;
    c_1704287_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zxx1000x001z11x0x1z0x0x1xz100zzzzzxzxzxxxxxxzzxzzxxzxzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
