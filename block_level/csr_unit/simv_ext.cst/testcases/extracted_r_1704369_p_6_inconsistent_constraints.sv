class c_1704369_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704369_6;
    c_1704369_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx11x1z1zxzzxx1z0x1xz000110x01zxxxzzzxzxxxzzxzzzzxxxxzzxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
