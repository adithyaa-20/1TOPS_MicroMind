class c_1702896_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702896_6;
    c_1702896_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0zxz01xzx0zxzz01xx110z10x0z1zzzxxxzzzxxzxxxxzxxxxzzzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
