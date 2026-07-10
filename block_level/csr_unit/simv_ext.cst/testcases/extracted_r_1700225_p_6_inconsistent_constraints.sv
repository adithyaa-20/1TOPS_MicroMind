class c_1700225_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700225_6;
    c_1700225_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx00x1111111x01111xzzx10x0x1zz1xzxxxxzzzzxzxxzxxxzxxxxzzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
