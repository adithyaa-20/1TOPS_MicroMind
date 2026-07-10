class c_1701903_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701903_6;
    c_1701903_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10zzxzz1z110z10x0zxxxxzxzx10z1xxzzxxxzzxxzxzxzzzxzxxxzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
