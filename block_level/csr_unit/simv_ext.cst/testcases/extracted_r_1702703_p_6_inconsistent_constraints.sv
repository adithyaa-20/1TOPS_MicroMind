class c_1702703_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702703_6;
    c_1702703_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11xzx0zz1zxxz010x1z0z00xxx1zzzxxzzxxzxxxzzxzzzzzzzzxxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
