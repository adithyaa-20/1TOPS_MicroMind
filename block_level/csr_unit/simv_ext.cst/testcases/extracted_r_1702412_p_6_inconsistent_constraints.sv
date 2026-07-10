class c_1702412_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702412_6;
    c_1702412_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxzz1z1011z0z0zx0xzx100z0zzxx11xxzzzxxzzzxxxzzxxxzzzzxzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
