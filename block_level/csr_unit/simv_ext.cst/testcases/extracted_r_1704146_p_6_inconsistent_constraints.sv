class c_1704146_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704146_6;
    c_1704146_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz00z0x1z010111x0x1zxx0111z1xz1xxzxzzxxxzzzxzzxzzzzxzxxxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
