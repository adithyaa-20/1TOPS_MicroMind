class c_1700938_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700938_6;
    c_1700938_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0xz100zz1z11xzx1xx110zx0z000zxxxzzzzxxzxxzzxxxzzxxzzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
