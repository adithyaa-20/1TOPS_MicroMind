class c_1700534_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700534_6;
    c_1700534_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x1010zx0x00x11xxx1z1zzx10z101zxxzzzzzxzxzzxxzxxzxxzxzxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
