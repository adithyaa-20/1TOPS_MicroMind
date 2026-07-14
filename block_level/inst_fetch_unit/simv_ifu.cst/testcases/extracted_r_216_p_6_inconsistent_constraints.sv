class c_216_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_216_6;
    c_216_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01010z0z1z1z00x00x0zxzxz1x011110zzxzzxxxxzzzzzzzzxzzzxzzzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
