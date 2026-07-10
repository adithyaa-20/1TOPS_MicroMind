class c_1701018_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701018_6;
    c_1701018_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx111x10zxxzz1z1z1xxz0xzx0z0zx1xxzxzxzxxxxxxzzxzzxzzxxxzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
