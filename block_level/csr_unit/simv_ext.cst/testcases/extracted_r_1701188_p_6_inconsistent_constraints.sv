class c_1701188_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701188_6;
    c_1701188_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z10x1z0zxxz1x11zxx0z11x1x1xzxzxxxxzzzzxxzzzzzxzxxzzzzzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
