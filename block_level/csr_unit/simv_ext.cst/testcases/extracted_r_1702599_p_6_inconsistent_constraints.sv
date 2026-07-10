class c_1702599_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702599_6;
    c_1702599_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x1z1z0x1z1zx11001z1zxx00111x0xzxxzxxxzxzxxxzxxzzzzxzzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
