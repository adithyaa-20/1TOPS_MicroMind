class c_74_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_74_6;
    c_74_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1zzz111x00x0z0x1z0xx1zxz00xz1zxxxzxxxxxxxxxxxzxxzzzzzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
