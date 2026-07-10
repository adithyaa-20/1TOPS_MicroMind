class c_1702184_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702184_6;
    c_1702184_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0x010z1zxz1z111xx00z1zz1xxx1zzzzzxxzzxzzzxzxzzxzxzzxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
