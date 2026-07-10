class c_1702093_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702093_6;
    c_1702093_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx1x00x10zxzx0x1zz1x11zx01111zxxxzzxzzzzxzzzzzzxzxzxxxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
