class c_1704462_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704462_6;
    c_1704462_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zxzxz1zx01x10zx1x11z00x0z1zzxzxxxxxxzxxxxxxxzzzxxxzzxxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
