class c_1700492_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700492_6;
    c_1700492_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zx1z1000x10101xzz1z0z0z10x0z1zxxxzxxxzxxzzzzxzxxzzzxzzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
