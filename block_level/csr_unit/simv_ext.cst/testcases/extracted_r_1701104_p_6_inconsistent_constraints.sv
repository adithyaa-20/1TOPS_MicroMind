class c_1701104_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701104_6;
    c_1701104_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zz00x01zxxz00x0x0xz0z100z0x1zzzzzxzzzzxzxxxzzxzzzzxxxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
