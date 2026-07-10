class c_1704613_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704613_6;
    c_1704613_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x000z0x11zx00zxxzz1x1xzx1zxxx1xzxzxxxzxxzxzxxzxzzxxzzxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
