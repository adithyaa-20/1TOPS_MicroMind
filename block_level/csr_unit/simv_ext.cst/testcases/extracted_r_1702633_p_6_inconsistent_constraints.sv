class c_1702633_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702633_6;
    c_1702633_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z0000101z1x0z0x1z0xz1x1z010x10xzxzxxxxzzzzzzzzxzzxzxxxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
