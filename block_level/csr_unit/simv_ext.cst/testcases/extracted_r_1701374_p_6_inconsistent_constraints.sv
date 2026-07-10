class c_1701374_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701374_6;
    c_1701374_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz000100010z1z01zxz1zzzz0x1xz1zzxzzxzxzxxzxxzzzzzzxzxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
