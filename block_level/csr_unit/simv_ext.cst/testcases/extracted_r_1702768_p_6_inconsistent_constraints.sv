class c_1702768_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702768_6;
    c_1702768_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zx01zz0x1xz1111z10x0x10zxz000xzzzzzzxzzzzzzzzzxzzzzxxxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
