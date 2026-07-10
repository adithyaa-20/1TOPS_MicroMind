class c_1703444_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703444_6;
    c_1703444_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zz1000xx0z1zxz111z10zzx00x101zzzxxxzxxxxxxxxzxxzzxxzzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
