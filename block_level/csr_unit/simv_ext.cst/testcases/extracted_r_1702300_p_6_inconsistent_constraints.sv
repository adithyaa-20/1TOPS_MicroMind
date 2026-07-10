class c_1702300_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702300_6;
    c_1702300_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0zzz11xz1zz11z1x1z10zx0x110zxzzzzzzzzzxxxzzxzzxxxzxxxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
