class c_1701917_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701917_6;
    c_1701917_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011x0z001011xx0z10z0x1zxxxxz1z1xzxxxxzzzxxxzxzzzxzxzxzxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
