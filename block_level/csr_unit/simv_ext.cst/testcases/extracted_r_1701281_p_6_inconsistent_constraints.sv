class c_1701281_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701281_6;
    c_1701281_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0zx00zx1z1x110z10xx0zx0xzx10xzxzxxzzxxxxzzzzxzzxxzxxzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
