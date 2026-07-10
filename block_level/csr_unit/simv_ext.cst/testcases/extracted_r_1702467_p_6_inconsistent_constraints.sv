class c_1702467_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702467_6;
    c_1702467_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zx0z0xz1zxz0z0x1zz1z11x00z1z0zxxxzxxzxzzzzzzxzxzxxzxxxxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
