class c_1703846_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703846_6;
    c_1703846_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1111z1x0x001zx1x00z101zx1z10xxzzxxzzzxxzzzzzxzxxxxzzzzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
