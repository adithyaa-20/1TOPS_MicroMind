class c_1703606_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703606_6;
    c_1703606_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxx1xxxx01xz100z00z1zxz1100zx1xxzzzzxzxxzxxxxzzzxxzxxzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
