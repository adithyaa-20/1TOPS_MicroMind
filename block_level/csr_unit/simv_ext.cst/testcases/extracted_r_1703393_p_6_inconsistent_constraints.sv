class c_1703393_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703393_6;
    c_1703393_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xzx1xx01111x0z1z1xz110x1010x0zzxxzzzzzzxzzzzzxxzxzzzzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
