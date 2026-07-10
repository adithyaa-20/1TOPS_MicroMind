class c_1703092_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703092_6;
    c_1703092_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11111xxxzzx1zx11xz1z11110z00x1x0xzzzzzxxxzzzxzzxzzxzxxxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
